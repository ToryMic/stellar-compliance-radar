# Architecture Document
# Stellar Compliance & Risk Radar

**Version:** 1.0.0  
**Date:** 2026-03-31

---

## 1. High-Level Architecture

```
┌──────────────────────────────────────────────────────────────────────┐
│                        STELLAR NETWORK                               │
│              Horizon API  (REST + SSE streams)                       │
└──────────────────────────┬───────────────────────────────────────────┘
                           │
                    ┌──────▼──────┐
                    │  Ingestion  │  Node.js event stream consumer
                    │   Engine    │  - transactions
                    │             │  - operations
                    │             │  - assets / offers
                    └──────┬──────┘
                           │
             ┌─────────────▼─────────────┐
             │       Risk Engine         │  Rule-based signal detection
             │  - Volume spike detector  │  (Phase 1: rules)
             │  - Liquidity monitor      │  (Phase 2+: ML anomaly)
             │  - Sanctions screener     │
             └─────────────┬─────────────┘
                           │
             ┌─────────────▼─────────────┐
             │        PostgreSQL          │
             │  - assets                  │
             │  - transactions (summary)  │
             │  - alerts                  │
             │  - risk_scores             │
             │  - sanctions_cache         │
             └─────────────┬─────────────┘
                           │
          ┌────────────────┼────────────────┐
          │                │                │
   ┌──────▼──────┐  ┌──────▼──────┐  ┌─────▼──────┐
   │  REST API   │  │  WebSocket  │  │ Scheduler  │
   │  (Express)  │  │   Server    │  │  (cron)    │
   └──────┬──────┘  └──────┬──────┘  └─────┬──────┘
          │                │               │
          └────────────────┼───────────────┘
                           │
                    ┌──────▼──────┐
                    │  Dashboard  │  React + Vite SPA
                    │   (SPA)     │  TailwindCSS
                    └─────────────┘
```

---

## 2. Component Breakdown

### 2.1 Ingestion Engine (`src/ingestion/`)
- Connects to Stellar Horizon SSE stream for real-time transaction/operation events
- Normalises raw Horizon payloads into internal schema
- Writes to PostgreSQL via connection pool
- Implements exponential backoff + reconnect on stream failure
- Publishes normalised events to an in-process EventEmitter bus (Phase 1) / Redis pub-sub (Phase 2+)

### 2.2 Risk Engine (`src/risk/`)
- Subscribes to ingestion event bus
- **Volume Spike Detector:** compares rolling 1h window against 24h baseline per asset; alerts if > 3σ
- **Liquidity Monitor:** tracks DEX orderbook depth for monitored assets; alerts on > 20% drop in 15min
- **Sanctions Screener:** checks every new wallet address against in-memory OFAC SDN set; alerts on match
- Writes `alerts` and updates `risk_scores` table
- Emits WebSocket events for live dashboard updates

### 2.3 REST API (`src/api/`)
- **Framework:** Express.js
- **Auth:** API key header (`X-API-Key`) — Phase 1 uses single env-var key
- **Endpoints (Phase 1):**
  - `GET /health` — liveness check
  - `GET /api/v1/assets` — list tracked assets with risk scores
  - `GET /api/v1/assets/:id` — single asset detail
  - `GET /api/v1/alerts` — paginated alert feed (filter by severity, asset)
  - `GET /api/v1/alerts/:id` — alert detail
  - `GET /api/v1/risk-scores` — current risk scores summary
  - `GET /api/v1/stats` — network stats (tx volume, active anchors)

### 2.4 WebSocket Server (`src/api/ws.js`)
- Upgrades `/ws` endpoint
- Broadcasts `alert.new`, `risk_score.updated`, `stats.tick` events
- Dashboard subscribes on load for live feed

### 2.5 Scheduler (`src/scheduler/`)
- Cron job every 6 hours: refresh OFAC SDN list from public URL
- Cron job every 5 min: recompute aggregate risk scores
- Cron job every 1 min: publish stats tick to WebSocket

### 2.6 Dashboard (`src/dashboard/`)
- **Framework:** React 18 + Vite
- **Styling:** TailwindCSS + shadcn/ui
- **Charts:** Recharts
- **Pages:**
  - `/` — Overview (stats cards, risk score heatmap, recent alerts)
  - `/assets` — Asset registry table with risk badges
  - `/alerts` — Alert feed with filtering
  - `/asset/:id` — Asset detail with volume chart

---

## 3. Database Schema (Phase 1)

```sql
-- Tracked Stellar assets
CREATE TABLE assets (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  asset_code    VARCHAR(12) NOT NULL,
  asset_issuer  VARCHAR(56) NOT NULL,
  asset_type    VARCHAR(20) NOT NULL,  -- 'credit_alphanum4' | 'credit_alphanum12' | 'native'
  first_seen    TIMESTAMPTZ DEFAULT NOW(),
  last_activity TIMESTAMPTZ,
  is_monitored  BOOLEAN DEFAULT TRUE,
  metadata      JSONB,
  UNIQUE(asset_code, asset_issuer)
);

-- Risk scores per asset (current snapshot)
CREATE TABLE risk_scores (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  asset_id    UUID REFERENCES assets(id),
  score       NUMERIC(4,2),           -- 0.00 to 10.00
  level       VARCHAR(10),            -- 'low' | 'medium' | 'high' | 'critical'
  factors     JSONB,                  -- contributing factors
  computed_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(asset_id)
);

-- Alert events
CREATE TABLE alerts (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  alert_type   VARCHAR(50) NOT NULL,  -- 'volume_spike' | 'liquidity_drop' | 'sanctions_match' | ...
  severity     VARCHAR(10) NOT NULL,  -- 'info' | 'medium' | 'high' | 'critical'
  asset_id     UUID REFERENCES assets(id),
  wallet       VARCHAR(56),
  description  TEXT,
  metadata     JSONB,
  resolved     BOOLEAN DEFAULT FALSE,
  created_at   TIMESTAMPTZ DEFAULT NOW(),
  resolved_at  TIMESTAMPTZ
);

-- Transaction volume buckets (1h granularity)
CREATE TABLE volume_buckets (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  asset_id    UUID REFERENCES assets(id),
  bucket_time TIMESTAMPTZ NOT NULL,  -- truncated to hour
  tx_count    INTEGER DEFAULT 0,
  volume      NUMERIC(30,7) DEFAULT 0,
  UNIQUE(asset_id, bucket_time)
);

-- Sanctions cache
CREATE TABLE sanctions_entries (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source      VARCHAR(20) NOT NULL,  -- 'OFAC_SDN' | 'EU' | 'UN'
  entity_name TEXT,
  wallet      VARCHAR(56),
  program     TEXT,
  raw         JSONB,
  synced_at   TIMESTAMPTZ DEFAULT NOW()
);
```

---

## 4. Technology Stack

| Layer | Technology | Rationale |
|---|---|---|
| Runtime | Node.js 22 (LTS) | Excellent SSE/async support, Stellar SDK native |
| API Framework | Express.js 4 | Lightweight, well-understood |
| Database | PostgreSQL 16 | JSONB flexibility + strong query support |
| ORM/Query | node-postgres (pg) | Direct SQL control, performant |
| Dashboard | React 18 + Vite | Fast build, modern ecosystem |
| Styling | TailwindCSS + shadcn/ui | Rapid professional UI |
| Charts | Recharts | React-native charting |
| Stellar SDK | @stellar/stellar-sdk | Official SDK for Horizon interaction |
| Scheduling | node-cron | Lightweight in-process scheduler |
| Testing | Jest + Supertest | Unit + integration tests |
| Containerisation | Docker + docker-compose | Local dev parity |

---

## 5. Deployment Architecture (Phase 1)

```
docker-compose up
├── postgres:16         (port 5432)
├── stellar-api         (port 3000)  — ingestion + risk + REST API
└── stellar-dashboard   (port 5173)  — Vite dev server (prod: nginx)
```

**Production target (Phase 2+):** Railway / Render / AWS ECS with managed RDS.

---

## 6. Security Considerations

- API key required for all non-health endpoints
- No private keys or mnemonics ever stored
- OFAC data fetched from official US Treasury URL only
- PostgreSQL credentials via environment variables only
- CORS restricted to dashboard origin in production
- Rate limiting middleware on all API routes (Phase 4 formal, Phase 1 basic)

---

## 7. Observability

- Structured JSON logging via `pino`
- `GET /health` returns DB connectivity + stream status
- `GET /metrics` (Phase 2) — Prometheus-compatible endpoint

---

## 8. Phase 1 Deliverables Checklist

- [x] `docker-compose.yml` — full local stack
- [x] `src/ingestion/` — Horizon SSE consumer
- [x] `src/risk/` — volume spike + sanctions screener
- [x] `src/api/` — REST endpoints + WebSocket
- [x] `src/scheduler/` — OFAC refresh + score recompute
- [x] `src/dashboard/` — React SPA (overview, assets, alerts)
- [x] `docs/PRD.md`
- [x] `docs/ARCHITECTURE.md`
- [x] `README.md` — setup instructions
- [x] `scripts/setup-github.sh` — repo creation + issues script
