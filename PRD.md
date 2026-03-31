# Product Requirements Document
# Stellar Compliance & Risk Radar

**Version:** 1.0.0  
**Date:** 2026-03-31  
**Status:** Active  
**Owner:** Engineering

---

## 1. Executive Summary

Stellar Compliance & Risk Radar is a monitoring and analytics platform that continuously scans Stellar network assets, anchors, and high-volume payment routes to flag risk signals. It exposes a real-time dashboard and REST/WebSocket API for compliance teams, regulated financial institutions, and institutional partners operating on the Stellar network.

As Stellar expands its Real-World Asset (RWA) and enterprise footprint in 2026, institutions require ongoing risk visibility—not just transaction speed. This platform satisfies AML/CFT monitoring obligations, supports anchor due diligence, and complements SDF's push toward institutional adoption.

---

## 2. Problem Statement

- Regulated entities (banks, MSBs, fintechs) using Stellar anchors have **no dedicated tooling** to monitor the risk profile of assets, anchors, or counterparties on-chain.
- Compliance teams must manually correlate Stellar Horizon data with sanctions lists, FATF guidance, and internal risk policies.
- Sudden liquidity drops, volume anomalies, or sanctions-linked wallets on a payment route are not surfaced proactively.
- There is no unified API for compliance automation or downstream SIEM/case management ingestion.

---

## 3. Goals & Success Metrics

| Goal | Metric | Target |
|---|---|---|
| Continuous chain monitoring | Data freshness | < 60s lag from Horizon |
| Risk signal accuracy | False positive rate | < 5% |
| API availability | Uptime | 99.9% |
| Dashboard usability | Time-to-first-alert | < 5 min for new user |
| Sanctions coverage | Watchlist sources | OFAC SDN, EU, UN |

---

## 4. Target Users

### Primary
- **Compliance Officers** at regulated fintechs or banks using Stellar anchors
- **Risk Analysts** performing ongoing transaction monitoring
- **Institutional Partners** (market makers, liquidity providers) monitoring their routes

### Secondary
- **SDF / Anchor operators** wanting visibility into their network health
- **Developers** integrating risk signals into their own compliance workflows via API

---

## 5. Feature Scope by Phase

### Phase 1 — Core Ingestion & Risk Engine (MVP) ✅
- Horizon streaming ingestion (transactions, operations, assets)
- Asset registry (track issued assets, anchors, issuers)
- Risk signal detection: volume spikes, liquidity drops, new high-value issuers
- Sanctions screening against OFAC SDN list (static + scheduled refresh)
- REST API: assets, alerts, risk scores
- Basic web dashboard: asset list, alert feed, risk score cards

### Phase 2 — Advanced Analytics & Anchor Intelligence
- Anchor health scoring (SEP-6, SEP-24, SEP-31 endpoint liveness)
- Payment route graph: visualise multi-hop paths and flag high-risk corridors
- Historical trend charts (7d, 30d, 90d) per asset/anchor
- Anomaly detection baseline (rolling z-score per asset)
- Webhook delivery for alerts to external systems

### Phase 3 — Sanctions & Entity Resolution
- Real-time OFAC/EU/UN sanctions feed integration
- Wallet clustering (heuristic address grouping)
- Known-entity tagging (CEXes, anchors, notable addresses)
- Case management: create, assign, and resolve compliance cases
- Audit log export (CSV, JSON) for regulatory submissions

### Phase 4 — Institutional API & Access Control
- API key management with scoped permissions
- Rate limiting and usage analytics
- Multi-tenant workspace support
- Webhook signature verification
- OpenAPI 3.1 spec + Postman collection

### Phase 5 — Alerting, Integrations & Enterprise
- Slack / Teams / PagerDuty alert routing
- SIEM connector (Splunk, Elastic)
- Role-based access control (RBAC) for dashboard
- SOC 2 audit trail support
- Scheduled compliance reports (PDF)

---

## 6. Non-Functional Requirements

- **Scalability:** Handle 10,000+ Stellar transactions/min at peak
- **Latency:** Alert generation within 30 seconds of on-chain confirmation
- **Security:** All API calls authenticated; secrets in env/vault; no private keys stored
- **Compliance:** GDPR-aware data handling; no PII stored beyond wallet addresses
- **Observability:** Structured logs, metrics endpoint, health check route

---

## 7. Constraints & Assumptions

- Uses Stellar Horizon public API and SSE streams (no private node required for Phase 1)
- OFAC SDN list available as public XML/CSV download
- No fiat payment processing — monitoring only, no transaction initiation
- Phase 1 targets a single-tenant deployment; multi-tenancy in Phase 4

---

## 8. Out of Scope (All Phases)

- Initiating or signing Stellar transactions
- Storing user private keys or mnemonics
- Replacing a full KYC/AML platform (this is a signal layer, not a decision engine)
- Legal advice or regulatory certification
