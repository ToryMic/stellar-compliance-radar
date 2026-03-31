import 'dotenv/config';
import http from 'http';
import { createApp }                   from './api/app.js';
import { attachWebSocket }             from './api/ws.js';
import { checkConnection }             from './db/connection.js';
import { logger }                      from './shared/logger.js';
import { startIngestion }              from './ingestion/horizon.js';
import { startRiskEngine }             from './risk/riskEngine.js';
import { loadSanctionsFromDB, refreshSanctionsList } from './risk/sanctions.js';
import { startScheduler }              from './scheduler/index.js';
import { startRouteTracker }           from './routes/routeGraph.js';
import { startClusterEngine }          from './entities/walletClusters.js';
import { startWebhookDispatcher }      from './webhooks/webhookService.js';
import { startNotificationDispatcher } from './notifications/notificationService.js';
import { runSIEMSync }                 from './notifications/siemConnector.js';

const PORT = parseInt(process.env.PORT || '3000', 10);

async function bootstrap() {
  logger.info('🚀 Stellar Compliance & Risk Radar starting (All Phases)...');

  const dbOk = await checkConnection();
  if (!dbOk) {
    logger.error('Cannot connect to database. Ensure PostgreSQL is running.');
    process.exit(1);
  }
  logger.info('Database connected ✓');

  const app    = createApp();
  const server = http.createServer(app);
  attachWebSocket(server);

  // Phase 1
  startRiskEngine();
  await loadSanctionsFromDB();
  refreshSanctionsList().catch(err => logger.warn({ err }, 'Initial sanctions refresh failed'));
  await startIngestion();
  startScheduler();

  // Phase 2
  startRouteTracker();
  startWebhookDispatcher();

  // Phase 3
  startClusterEngine();

  // Phase 5
  startNotificationDispatcher();
  // SIEM sync runs on scheduler (every 5 min) — initial sync on boot
  runSIEMSync().catch(err => logger.debug({ err }, 'Initial SIEM sync skipped (no connectors configured)'));

  server.listen(PORT, () => {
    logger.info(`✅ API listening on http://localhost:${PORT}`);
    logger.info(`   WebSocket at   ws://localhost:${PORT}/ws`);
    logger.info(`   Health check:  http://localhost:${PORT}/health`);
    logger.info('   Phases active: 1, 2, 3, 4, 5');
  });

  const shutdown = () => server.close(() => process.exit(0));
  process.on('SIGTERM', shutdown);
  process.on('SIGINT',  shutdown);
}

bootstrap().catch(err => {
  console.error('Fatal bootstrap error:', err);
  process.exit(1);
});
