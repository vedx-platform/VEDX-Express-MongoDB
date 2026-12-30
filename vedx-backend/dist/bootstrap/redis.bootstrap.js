import { Redis } from 'ioredis';
import config from '../config/index.js';
import { logger } from '../shared/observability/index.js';
export const redis = new Redis(config.redisUri, {
    maxRetriesPerRequest: config.redisMaxRetries,
    enableReadyCheck: config.redisEnableReadyCheck,
    lazyConnect: config.redisLazyConnect,
});
redis.on('error', (error) => {
    logger.error({ err: error }, '❌ Redis error');
});
export const closeRedis = async () => {
    try {
        if (redis.status !== 'end') {
            await redis.quit();
            logger.info('🛑 Redis connection closed');
        }
    }
    catch (error) {
        logger.error({ err: error }, '❌ Error closing Redis connection');
    }
};
export default async () => {
    try {
        logger.info('🚀 Redis bootstrap started');
        // Guard against calling connect() if already connecting/connected
        if (redis.status === 'wait') {
            await redis.connect();
        }
        else {
            // Wait for ready if already connecting
            await new Promise((resolve, reject) => {
                if (redis.status === 'ready')
                    return resolve();
                redis.once('ready', resolve);
                redis.once('error', reject);
            });
        }
        logger.info('✅  Connected to Redis');
    }
    catch (error) {
        logger.error({ err: error }, '❌ Redis connection error');
        throw error;
    }
};
