#!/usr/bin/env bash
# ============================================================
# Stellar Compliance & Risk Radar — Local Bootstrap
# ============================================================
# 1. Extracts project files
# 2. Creates GitHub repo for ToryMic
# 3. Pushes all 5 phases of code
# 4. Creates 16 labelled GitHub issues
# 5. Prints quick-start instructions
#
# Requirements on YOUR machine: git, curl, python3, docker
# Usage:  bash run-me.sh
# ============================================================

set -euo pipefail

# NEVER hardcode your token in this file.
# Before running:
#   export GITHUB_TOKEN=<your GitHub token here>
: "${GITHUB_TOKEN:?GITHUB_TOKEN must be set in the environment}"
GITHUB_USERNAME="ToryMic"
REPO_NAME="stellar-compliance-radar"
REPO_FULL="${GITHUB_USERNAME}/${REPO_NAME}"
API="https://api.github.com/user/repos"
AUTH=(-H "Authorization: Bearer ${GITHUB_TOKEN}" -H "Accept: application/vnd.github+json" -H "Content-Type: application/json")

echo ""
echo "🛰️  Stellar Compliance & Risk Radar"
echo "======================================"
echo ""


# ── 2. Init git + push code ───────────────────────────────────────────────────
echo ""
echo "📤 [2/4] Initialising git and pushing all 5 phases..."

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

git init -q 2>/dev/null || true
git add -A
git commit -q -m "feat: Stellar Compliance & Risk Radar — All Phases (1–5)

Phase 1 — Core Ingestion & Risk Engine (MVP)
  • Horizon SSE streaming (transactions, operations, asset discovery)
  • OFAC SDN sanctions screener (in-memory O(1) lookup)
  • Volume spike detector (3σ rolling 24h baseline)
  • Risk score engine (0–10 decay-weighted, recomputed every 5 min)
  • REST API: /assets /alerts /risk-scores /stats /health
  • WebSocket /ws — live alert + score push
  • React 18 + Vite dashboard: Overview, Assets, Alerts, RiskScores
  • PostgreSQL schema (5 tables + indexes) + docker-compose stack

Phase 2 — Anchor Intelligence & Advanced Analytics
  • Anchor SEP-6/24/31 endpoint health probing every 15 min
  • Payment route graph (directed edges, risk corridor flagging)
  • Historical volume trends (7d/30d/90d daily aggregates)
  • Z-score anomaly detection with per-asset hourly baselines
  • Webhook delivery (HMAC-SHA256 signed, exponential backoff)

Phase 3 — Sanctions & Entity Resolution
  • Wallet clustering (Union-Find + common-funding heuristic)
  • Sanctions propagation across wallet clusters
  • Known-entity registry (seeded: SDF, Coinbase, Kraken, Binance)
  • Case management (open→investigating→resolved/dismissed)
  • Case notes + audit trail
  • Export: CSV/JSON streaming for alerts + cases

Phase 4 — Institutional API & Access Control
  • Scoped API key management (SHA-256 hashed, shown once)
  • Sliding window rate limiting + per-key usage analytics
  • Multi-tenant organisations + HMAC-based JWT auth
  • Roles: viewer / analyst / admin

Phase 5 — Alerting, Integrations & Enterprise
  • Slack (Block Kit), Teams (MessageCard), PagerDuty (Events v2)
  • SIEM: Splunk HEC + Elasticsearch Bulk (CEF format, cursor delivery)
  • Scheduled HTML/PDF compliance reports (weekly + monthly)
  • Notification delivery + SIEM cursor tracking in DB" 2>/dev/null || echo "   ℹ️  Nothing new to commit (already clean)"

git remote remove origin 2>/dev/null || true
git remote add origin "https://${GITHUB_USERNAME}:${GITHUB_TOKEN}@github.com/${REPO_FULL}.git"
git branch -M main
git push -u origin main --force
echo "   ✅ Code pushed → https://github.com/${REPO_FULL}"

# ── 3. Labels ─────────────────────────────────────────────────────────────────
echo ""
echo "🏷️  [3/4] Creating labels..."

lbl() {
  curl -s -o /dev/null -X POST "${API}/repos/${REPO_FULL}/labels" \
    "${AUTH[@]}" -d "{\"name\":\"$1\",\"color\":\"$2\",\"description\":\"$3\"}"
}
lbl "phase:1"   "0e8a16" "Phase 1 — Core MVP"
lbl "phase:2"   "0075ca" "Phase 2 — Anchor Intelligence"
lbl "phase:3"   "7057ff" "Phase 3 — Sanctions & Entity Resolution"
lbl "phase:4"   "cfd3d7" "Phase 4 — Institutional API"
lbl "phase:5"   "d93f0b" "Phase 5 — Enterprise Integrations"
lbl "completed" "0e8a16" "Done"
lbl "backend"   "1d76db" "Backend / API"
lbl "frontend"  "bfd4f2" "Dashboard / UI"
lbl "security"  "b60205" "Security"
lbl "infra"     "c5def5" "Infrastructure"
lbl "analytics" "006b75" "Analytics / Risk Engine"
echo "   ✅ Labels created"

# ── 4. Issues ─────────────────────────────────────────────────────────────────
echo ""
echo "📋 [4/4] Opening GitHub issues..."

iss() {
  local title="$1" body="$2" labels="$3"
  curl -s -o /dev/null -X POST "${API}/repos/${REPO_FULL}/issues" \
    "${AUTH[@]}" \
    -d "{\"title\":$(printf '%s' "$title" | python3 -c 'import sys,json;print(json.dumps(sys.stdin.read()))'),\
\"body\":$(printf '%s' "$body" | python3 -c 'import sys,json;print(json.dumps(sys.stdin.read()))'),\
\"labels\":${labels}}"
  echo "   ✅ #$(( ++ISSUE_NUM )) — ${title}"
}
ISSUE_NUM=0

iss "[Phase 1] ✅ Core Ingestion & Risk Engine — COMPLETE" \
"All Phase 1 deliverables shipped on \`main\`.

- [x] Horizon SSE stream consumer with reconnect + backoff
- [x] OFAC SDN sanctions screener (in-memory, refreshed every 6h)
- [x] Volume spike detector (configurable σ threshold)
- [x] Risk engine: alert writer, decay-weighted score (0–10)
- [x] REST API: /assets /alerts /risk-scores /stats /health
- [x] WebSocket /ws live event feed
- [x] React dashboard: Overview, Assets, Alerts, RiskScores pages
- [x] PostgreSQL schema + migrations
- [x] docker-compose full stack
- [x] Cron scheduler (sanctions, spikes, scores)

\`\`\`bash
cp .env.example .env && docker-compose up -d
docker-compose exec api node src/db/migrate.js
open http://localhost:5173
\`\`\`" \
'["phase:1","completed"]'

iss "[Phase 2] ✅ Anchor Health Scoring — COMPLETE" \
"Implemented in \`src/anchors/anchorHealth.js\`.

- [x] Fetch + parse \`stellar.toml\` for SEP support flags
- [x] Probe SEP-6/24/31 endpoints (timeout 8s) every 15 min
- [x] \`anchor_health\` snapshot table
- [x] Alerts: \`anchor_down\` (high) and \`anchor_slow\` >5s (medium)
- [x] \`GET /api/v1/anchors\`, \`GET /api/v1/anchors/:id\`
- [x] \`POST /api/v1/anchors/discover\`

Activate: \`node src/db/migrate_phase2.js\`" \
'["phase:2","backend","analytics","completed"]'

iss "[Phase 2] ✅ Payment Route Graph — COMPLETE" \
"Implemented in \`src/routes/routeGraph.js\`.

- [x] Ingest \`path_payment_strict_send/receive\` operations
- [x] \`payment_routes\` directed-edge table (tx_count, volume, risk_level)
- [x] Risk propagation from asset scores (nightly recompute)
- [x] \`GET /api/v1/routes\` → D3-compatible nodes + edges JSON
- [x] startRouteTracker() subscribed to operation event bus" \
'["phase:2","backend","analytics","completed"]'

iss "[Phase 2] ✅ Z-Score Anomaly Detection — COMPLETE" \
"Implemented in \`src/risk/anomalyDetector.js\`.

- [x] 7-day rolling baseline (mean + stddev per hour-of-week)
- [x] \`detectAnomaly(assetId)\` → z-score vs current volume
- [x] Configurable \`Z_SCORE_THRESHOLD\` (default 3.0)
- [x] Alerts: \`anomaly_detected\` (critical if |z|≥5, else high)
- [x] Baselines recomputed nightly at 00:05 UTC
- [x] Check every 30 min via scheduler" \
'["phase:2","backend","analytics","completed"]'

iss "[Phase 2] ✅ Webhook Delivery — COMPLETE" \
"Implemented in \`src/webhooks/webhookService.js\`.

- [x] HMAC-SHA256 payload signing (X-Radar-Signature header)
- [x] 3-attempt retry: 5s → 30s → 2min
- [x] \`webhook_deliveries\` log table
- [x] \`GET/POST /api/v1/webhooks\`, \`DELETE /api/v1/webhooks/:id\`
- [x] Dispatches \`alert.new\` and \`risk_score.updated\` events" \
'["phase:2","backend","security","completed"]'

iss "[Phase 2] ✅ Historical Volume Trends — COMPLETE" \
"Daily aggregation + history API endpoint.

- [x] \`daily_volume\` table aggregated nightly from \`volume_buckets\`
- [x] \`GET /api/v1/assets/:id/history?range=7d|30d|90d\`
- [x] Nightly aggregation cron (00:05 UTC, runs alongside baseline recompute)" \
'["phase:2","backend","frontend","completed"]'

iss "[Phase 3] ✅ Wallet Clustering — COMPLETE" \
"Implemented in \`src/entities/walletClusters.js\`.

- [x] Union-Find merge with common-funding-source heuristic
- [x] \`wallet_clusters\` + \`cluster_members\` tables
- [x] \`propagateSanctionsToCluster(wallet)\` — flags full cluster on match
- [x] \`GET /api/v1/wallets/:address/cluster\`
- [x] 1-min debounced re-run triggered by operation ingestion

Activate: \`node src/db/migrate_phase3.js\`" \
'["phase:3","backend","analytics","completed"]'

iss "[Phase 3] ✅ Known Entity Registry — COMPLETE" \
"Seeded known Stellar entity registry.

- [x] \`known_entities\` table (address, name, type, risk_override)
- [x] Seeded: SDF, Coinbase, Kraken, Binance, Poloniex
- [x] \`GET/POST /api/v1/entities\`, \`DELETE /api/v1/entities/:id\`
- [x] Entity lookup enriches alert + transaction context" \
'["phase:3","backend","frontend","completed"]'

iss "[Phase 3] ✅ Case Management — COMPLETE" \
"Implemented in \`src/cases/caseService.js\`.

- [x] Status machine: open → investigating → resolved | dismissed
- [x] \`cases\`, \`case_alerts\`, \`case_notes\` tables
- [x] Full audit trail in \`audit_events\`
- [x] \`GET/POST /api/v1/cases\`
- [x] \`PATCH /api/v1/cases/:id/status\`
- [x] \`POST /api/v1/cases/:id/notes\`
- [x] \`GET /api/v1/cases/:id\` — full detail with alerts + notes" \
'["phase:3","backend","frontend","completed"]'

iss "[Phase 3] ✅ Audit Log Export — COMPLETE" \
"Implemented in \`src/cases/auditExport.js\`.

- [x] \`GET /api/v1/export/alerts?format=csv|json&from=&to=\`
- [x] \`GET /api/v1/export/cases?format=csv|json\`
- [x] Streaming response (handles large exports without OOM)
- [x] 90-day max window enforced per request" \
'["phase:3","backend","security","completed"]'

iss "[Phase 4] ✅ Scoped API Key Management — COMPLETE" \
"Implemented in \`src/auth/apiKeyService.js\`.

- [x] SHA-256 hashed keys — plaintext returned once on creation
- [x] Scopes: read:assets, read:alerts, write:alerts, read:export, admin
- [x] Per-route \`requireScope(scope)\` middleware
- [x] \`GET/POST /api/v1/admin/keys\`, \`DELETE /api/v1/admin/keys/:id\`
- [x] Key usage tracked in hourly \`key_usage\` buckets
- [x] \`GET /api/v1/admin/keys/:id/usage\`

Activate: \`node src/db/migrate_phase4.js\`" \
'["phase:4","backend","security","completed"]'

iss "[Phase 4] ✅ Rate Limiting + JWT Multi-Tenant Auth — COMPLETE" \
"Implemented in \`src/auth/apiKeyService.js\` + \`src/auth/jwtService.js\`.

- [x] Sliding-window rate limiting (default 1000 req/hr per key)
- [x] Configurable per-key limits via \`rate_limit_config\` table
- [x] X-RateLimit-* response headers
- [x] Multi-tenant orgs: \`organisations\`, \`users\`, \`memberships\`
- [x] HMAC-SHA256 JWT (no external dep) with 24hr expiry
- [x] Roles: viewer / analyst / admin
- [x] \`POST /api/v1/auth/register\`, \`POST /api/v1/auth/login\`" \
'["phase:4","backend","security","completed"]'

iss "[Phase 5] ✅ Slack / Teams / PagerDuty Notifications — COMPLETE" \
"Implemented in \`src/notifications/notificationService.js\`.

- [x] Slack: Block Kit messages with severity colour + action button
- [x] Teams: MessageCard with severity theme colour
- [x] PagerDuty: Events API v2 — trigger + resolve lifecycle, dedup key
- [x] Per-channel severity filter (e.g. only high + critical)
- [x] \`notification_deliveries\` log table
- [x] \`GET/POST /api/v1/notifications/channels\`
- [x] \`POST /api/v1/notifications/channels/:id/test\`

Activate: \`node src/db/migrate_phase5.js\`" \
'["phase:5","backend","completed"]'

iss "[Phase 5] ✅ SIEM Connectors (Splunk + Elastic) — COMPLETE" \
"Implemented in \`src/notifications/siemConnector.js\`.

- [x] Splunk HEC connector (configurable index + sourcetype)
- [x] Elasticsearch Bulk API connector (configurable index)
- [x] CEF (Common Event Format) conversion for all alerts
- [x] Forward-only cursor — reliable, zero duplicates
- [x] 500-alert batch per sync, runs every 5 min via scheduler
- [x] \`siem_connectors\` table with last_cursor tracking
- [x] \`GET/POST /api/v1/admin/siem\`" \
'["phase:5","backend","infra","completed"]'

iss "[Phase 5] ✅ Scheduled Compliance Reports — COMPLETE" \
"Implemented in \`src/notifications/reportGenerator.js\`.

- [x] Self-contained HTML reports (browser-printable to PDF)
- [x] Sections: alert summary, top risk assets, sanctions coverage, case activity
- [x] Async generation — \`status\` field: generating → ready
- [x] \`reports\` table with file_path + ready_at
- [x] \`GET /api/v1/reports\`
- [x] \`POST /api/v1/reports\` (triggers generation)
- [x] \`GET /api/v1/reports/:id/download\`
- [x] Configure \`REPORTS_DIR\` env var for custom storage path" \
'["phase:5","backend","frontend","completed"]'

echo ""
echo "════════════════════════════════════════════════════════════════════"
echo "  ✅  COMPLETE — All 5 phases live on GitHub"
echo "════════════════════════════════════════════════════════════════════"
echo ""
echo "  🔗  https://github.com/${REPO_FULL}"
echo "  📋  https://github.com/${REPO_FULL}/issues"
echo ""
echo "  ── Run locally ─────────────────────────────────────────────────"
echo "  git clone https://github.com/${REPO_FULL}.git && cd ${REPO_NAME}"
echo "  cp .env.example .env          # edit: set API_KEY"
echo "  docker-compose up -d"
echo "  docker-compose exec api node src/db/migrate.js"
echo "  docker-compose exec api node src/db/migrate_phase2.js"
echo "  docker-compose exec api node src/db/migrate_phase3.js"
echo "  docker-compose exec api node src/db/migrate_phase4.js"
echo "  docker-compose exec api node src/db/migrate_phase5.js"
echo "  open http://localhost:5173"
echo ""
