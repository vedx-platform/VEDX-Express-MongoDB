import { Queue } from 'bullmq';
import { createQueueRedisConnection } from '../queue.config.js';
import { instrumentQueue } from '../../../shared/observability/index.js';
export const CRON_QUEUE_NAME = 'cron-jobs';
export const cronQueue = new Queue(CRON_QUEUE_NAME, {
    connection: createQueueRedisConnection(),
    defaultJobOptions: {
        attempts: 3,
        backoff: {
            type: 'exponential',
            delay: 5000,
        },
        removeOnComplete: true,
        removeOnFail: false,
    },
});
instrumentQueue(cronQueue);
