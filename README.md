# 🛰️ Stellar Compliance & Risk Radar

A monitoring and analytics platform that continuously scans Stellar assets, anchors, and payment routes to flag risk signals — exposing a real-time dashboard and REST/WebSocket API for compliance teams and institutional partners.

![Phase 1](https://img.shields.io/badge/Phase-1%20MVP-blue)
![Node 22](https://img.shields.io/badge/Node.js-22-green)
![PostgreSQL 16](https://img.shields.io/badge/PostgreSQL-16-blue)
![React 18](https://img.shields.io/badge/React-18-61dafb)

---

## Features (Phase 1)

- **Live Horizon ingestion** — streams transactions and operations via SSE
- **Volume spike detection** — flags assets with abnormal 1h volume vs 24h rolling average
- **OFAC sanctions screening** — checks every wallet against the SDN list in real-time
- **Risk score engine** — per-asset 0–10 risk score updated every 5 minutes
- **REST API** — assets, alerts, risk scores with filtering and pagination
- **WebSocket feed** — live alert and score updates pushed to dashboard
- **React dashboard** — Overview, Asset Registry, Alert Feed, Risk Scores pages

---

## Quick Start (Docker)

```bash
# 1. Clone
git clone https://github.com/YOUR_USERNAME/stellar-compliance-radar.git
cd stellar-compliance-radar

# 2. Configure
cp .env.example .env
# Edit .env — at minimum set a strong API_KEY

# 3. Start everything
docker-compose up -d

# 4. Run database migrations
docker-compose exec api node src/db/migrate.js

# 5. Open dashboard
open http://localhost:5173
```

The API is available at `http://localhost:3000`.

---

## Local Development (without Docker)

### Prerequisites
- Node.js 22+
- PostgreSQL 16+

```bash
# Install backend dependencies
npm install

# Install dashboard dependencies
cd src/dashboard && npm install && cd ../..

# Configure environment
cp .env.example .env
# Set DATABASE_URL to your local Postgres instance

# Run migrations
npm run migrate

# Start API (with file watching)
npm run dev

# Start dashboard (separate terminal)
cd src/dashboard && npm run dev
```

---

## API Reference

All endpoints (except `/health`) require the `X-API-Key` header.

```
X-API-Key: your-api-key-here
```

### Endpoints

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/health` | Liveness check — DB + stream status |
| `GET` | `/api/v1/assets` | List assets with risk scores |
| `GET` | `/api/v1/assets/:id` | Asset detail + 24h volume history |
| `GET` | `/api/v1/alerts` | Paginated alert feed |
| `GET` | `/api/v1/alerts/:id` | Alert detail |
| `PATCH` | `/api/v1/alerts/:id/resolve` | Mark alert as resolved |
| `GET` | `/api/v1/risk-scores` | All current risk scores |
| `GET` | `/api/v1/stats` | Network + sanctions + ingestion stats |

### Query Parameters

**`GET /api/v1/assets`**
- `page`, `limit` — pagination
- `level` — filter by risk level (`low`, `medium`, `high`, `critical`)
- `monitored` — `true` / `false`

**`GET /api/v1/alerts`**
- `page`, `limit`
- `severity` — `info`, `medium`, `high`, `critical`
- `alert_type` — `volume_spike`, `sanctions_match`, `liquidity_drop`
- `asset_id` — filter by asset UUID
- `resolved` — `true` / `false`

### WebSocket

Connect to `ws://localhost:3000/ws`. No auth required for Phase 1.

Events pushed by server:

```json
{ "type": "alert.new",           "payload": { ...alert },      "timestamp": "..." }
{ "type": "risk_score.updated",  "payload": { ...score },      "timestamp": "..." }
{ "type": "stats.tick",          "payload": { ...stats },      "timestamp": "..." }
{ "type": "asset.discovered",    "payload": { ...asset },      "timestamp": "..." }
```

### Example Requests

```bash
# Health check
curl http://localhost:3000/health

# Get all assets
curl -H "X-API-Key: your-key" http://localhost:3000/api/v1/assets

# Get open critical alerts
curl -H "X-API-Key: your-key" \
  "http://localhost:3000/api/v1/alerts?severity=critical&resolved=false"

# Resolve an alert
curl -X PATCH -H "X-API-Key: your-key" \
  http://localhost:3000/api/v1/alerts/{id}/resolve
```

---

## Architecture

See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for full system design.

```
Stellar Horizon SSE
       ↓
Ingestion Engine  →  EventBus  →  Risk Engine
       ↓                               ↓
  PostgreSQL  ←────────────────  Alert Writer
       ↓
  REST API + WebSocket
       ↓
  React Dashboard
```

---

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `DATABASE_URL` | — | PostgreSQL connection string |
| `PORT` | `3000` | API server port |
| `API_KEY` | — | Secret key for API authentication |
| `HORIZON_URL` | `https://horizon.stellar.org` | Stellar Horizon endpoint |
| `SPIKE_MULTIPLIER` | `3` | Volume spike threshold (multiples of 24h avg) |
| `LIQUIDITY_DROP_THRESHOLD` | `20` | Liquidity drop alert threshold (%) |
| `OFAC_SDN_URL` | Treasury URL | OFAC SDN list endpoint |
| `SANCTIONS_REFRESH_HOURS` | `6` | How often to refresh the sanctions list |
| `LOG_LEVEL` | `info` | Logging level |
| `LOG_FORMAT` | `pretty` | `pretty` (dev) or `json` (prod) |

---

## Roadmap

| Phase | Description | Status |
|-------|-------------|--------|
| 1 | Core ingestion, risk engine, REST API, dashboard | ✅ Complete |
| 2 | Anchor health scoring, payment route graph, anomaly detection, webhooks | 🔜 |
| 3 | Sanctions entity resolution, wallet clustering, case management | 🔜 |
| 4 | Multi-tenant API, key management, rate limiting, OpenAPI spec | 🔜 |
| 5 | Slack/Teams/PagerDuty alerts, SIEM connectors, RBAC, compliance reports | 🔜 |

See [GitHub Issues](../../issues) for detailed Phase 2–5 tickets.

---

## Project Structure

```
stellar-compliance-radar/
├── docs/
│   ├── PRD.md
│   └── ARCHITECTURE.md
├── src/
│   ├── api/
│   │   ├── app.js              # Express app
│   │   ├── ws.js               # WebSocket server
│   │   ├── stats.js            # Network stats helper
│   │   ├── middleware/
│   │   │   └── auth.js
│   │   └── routes/
│   │       ├── assets.js
│   │       ├── alerts.js
│   │       └── riskScores.js
│   ├── db/
│   │   ├── connection.js       # pg pool
│   │   └── migrate.js          # Schema migrations
│   ├── ingestion/
│   │   └── horizon.js          # Horizon SSE consumer
│   ├── risk/
│   │   ├── riskEngine.js       # Alert creator + score engine
│   │   ├── sanctions.js        # OFAC SDN screener
│   │   └── volumeSpike.js      # Spike detector
│   ├── scheduler/
│   │   └── index.js            # Cron jobs
│   ├── shared/
│   │   ├── eventBus.js
│   │   └── logger.js
│   ├── dashboard/              # React SPA
│   │   ├── src/
│   │   │   ├── App.jsx
│   │   │   ├── main.jsx
│   │   │   ├── index.css
│   │   │   ├── lib/api.js
│   │   │   ├── components/
│   │   │   └── pages/
│   │   ├── Dockerfile
│   │   └── nginx.conf
│   └── index.js                # Bootstrap entry point
├── .env.example
├── docker-compose.yml
├── Dockerfile
└── package.json
```

---

## Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Commit changes: `git commit -m 'feat: add your feature'`
4. Push and open a Pull Request

---

## License

MIT
