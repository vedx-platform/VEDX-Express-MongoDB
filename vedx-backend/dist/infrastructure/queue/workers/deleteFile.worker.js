// src/queue/workers/deleteFile.worker.ts
import { redis } from '../../../bootstrap/redis.bootstrap.js';
import { storageService } from '../../storage/index.js';
import logger from '../../../shared/utils/logger.util.js';
let isRunning = false;
let workerRedis = null;
/**
 * Start the background queue worker loop.
 */
export async function startDeleteFileWorker() {
    if (isRunning)
        return;
    isRunning = true;
    logger.info('👷 Background delete worker starting...');
    // Create a dedicated Redis connection for the blocking pop command
    workerRedis = redis.duplicate();
    try {
        if (workerRedis.status === 'wait') {
            await workerRedis.connect();
        }
        logger.info('👷 Background delete worker started listening...');
    }
    catch (err) {
        logger.error('❌ Failed to connect background delete worker Redis connection:', err);
        isRunning = false;
        return;
    }
    // Run async loop without blocking the main start thread
    (async () => {
        while (isRunning) {
            try {
                const result = await workerRedis.brpop('queue:file-delete', 10);
                if (result) {
                    const [, value] = result;
                    const { key } = JSON.parse(value);
                    logger.info(`🗑️ Background worker processing delete for key="${key}"`);
                    await storageService.deleteFile(key);
                }
            }
            catch (error) {
                // Skip errors if we are intentionally stopping the worker
                if (!isRunning)
                    break;
                logger.error('❌ Error in background delete worker:', error);
                // Throttle retry loop in case of database or connection error
                await new Promise((resolve) => setTimeout(resolve, 5000));
            }
        }
    })();
}
/**
 * Stop the background queue worker loop.
 */
export function stopDeleteFileWorker() {
    isRunning = false;
    if (workerRedis) {
        workerRedis.quit().catch(() => { });
        workerRedis = null;
    }
    logger.info('👷 Background delete worker stopping...');
}
