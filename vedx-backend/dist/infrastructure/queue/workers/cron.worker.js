import { Worker } from 'bullmq';
import { createQueueRedisConnection } from '../queue.config.js';
import { CRON_QUEUE_NAME } from '../queues/cron.queue.js';
import { runFileCleanupJob } from '../../../modules/core/platform/file/index.js';
import { UserService } from '../../../modules/core/identity/user/index.js';
import { logger, instrumentWorker } from '../../../shared/observability/index.js';
let cronWorker = null;
export const startCronWorker = () => {
    if (cronWorker)
        return cronWorker;
    logger.info('👷 Starting BullMQ Cron Worker...');
    cronWorker = new Worker(CRON_QUEUE_NAME, async (job) => {
        logger.info({ jobId: job.id, jobName: job.name }, `⏰ Executing cron job: ${job.name}`);
        switch (job.name) {
            case 'file-cleanup':
                await runFileCleanupJob();
                break;
            case 'auto-unsuspend':
                await UserService.autoUnsuspendExpired();
                break;
            default:
                logger.warn(`Unknown cron job: ${job.name}`);
        }
    }, {
        connection: createQueueRedisConnection(),
        concurrency: 1,
    });
    instrumentWorker(cronWorker);
    return cronWorker;
};
