// src/queue/jobs/deleteFile.job.ts
import { redis } from '../../../bootstrap/redis.bootstrap.js';
import logger from '../../../shared/utils/logger.util.js';
/**
 * Enqueue a storage key for physical deletion in Redis queue.
 */
export async function enqueueFileDelete(key) {
    try {
        await redis.lpush('queue:file-delete', JSON.stringify({ key }));
        logger.info(`📋 Background delete enqueued for key="${key}"`);
    }
    catch (error) {
        logger.error(`❌ Failed to enqueue background delete for key="${key}":`, error);
    }
}
