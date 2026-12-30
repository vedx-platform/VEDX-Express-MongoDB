import { createServer } from 'http';
import app from './app.js';
import config from './config/index.js';
import { logger, captureException } from './shared/observability/index.js';
import bootstrap from './bootstrap/index.js';
import socketService from './infrastructure/sockets/index.js';
import { stopDeleteFileWorker, closeFileDeleteQueue } from './infrastructure/queue/index.js';
import { closeRedis } from './bootstrap/redis.bootstrap.js';
import { closeDatabase } from './bootstrap/database.bootstrap.js';
const httpServer = createServer(app);
let isShuttingDown = false;
async function gracefulShutdown(signal, exitCode = 0) {
    if (isShuttingDown)
        return;
    isShuttingDown = true;
    logger.info(`🛑 Received ${signal}. Initiating graceful shutdown...`);
    // Force exit safety timeout (10 seconds)
    const forceExitTimeout = setTimeout(() => {
        logger.error('⚠️ Graceful shutdown timed out after 10s. Forcing exit.');
        process.exit(1);
    }, 10000);
    forceExitTimeout.unref();
    try {
        // 1. Stop HTTP server from accepting new connections
        await new Promise((resolve) => {
            httpServer.close((err) => {
                if (err) {
                    logger.error({ err }, 'Error closing HTTP server');
                }
                else {
                    logger.info('✅ HTTP server stopped accepting connections');
                }
                resolve();
            });
        });
        // 2. Close Socket.io server
        await socketService.close();
        // 3. Stop background workers & queues
        await stopDeleteFileWorker();
        await closeFileDeleteQueue();
        // 4. Close Redis client
        await closeRedis();
        // 5. Close Database connection pool
        await closeDatabase();
        logger.info('👋 Graceful shutdown completed cleanly.');
        process.exit(exitCode);
    }
    catch (error) {
        logger.error({ err: error }, '❌ Error during graceful shutdown');
        process.exit(1);
    }
}
const startServer = async () => {
    // Bootstrap infrastructure and modules
    await bootstrap(httpServer);
    httpServer.listen(config.port, () => {
        logger.info(`🚀 Server listening on port ${config.port} in ${config.nodeEnv} mode`);
    });
    const unexpectedErrorHandler = (error, origin) => {
        logger.fatal({ err: error, origin }, `❌ Fatal: ${origin}`);
        captureException(error, { extra: { origin } });
        gracefulShutdown(origin, 1);
    };
    process.on('uncaughtException', (err) => unexpectedErrorHandler(err, 'uncaughtException'));
    process.on('unhandledRejection', (reason) => {
        const error = reason instanceof Error ? reason : new Error(String(reason));
        unexpectedErrorHandler(error, 'unhandledRejection');
    });
    process.on('SIGTERM', () => gracefulShutdown('SIGTERM', 0));
    process.on('SIGINT', () => gracefulShutdown('SIGINT', 0));
};
startServer().catch((error) => {
    logger.fatal({ err: error }, '❌ Failed to start server');
    captureException(error);
    process.exit(1);
});
