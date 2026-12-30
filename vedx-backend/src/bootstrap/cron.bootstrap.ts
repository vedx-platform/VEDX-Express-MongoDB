import { cronQueue } from '../infrastructure/queue/queues/cron.queue.js';
import { startCronWorker } from '../infrastructure/queue/workers/cron.worker.js';
import { logger } from '../shared/observability/index.js';

export default async (): Promise<void> => {
  logger.info('⏰ Initializing BullMQ Cron System...');

  // Start the background cron worker to process scheduled jobs
  startCronWorker();

  // Register repeatable file cleanup (every 1 hour)
  await cronQueue.upsertJobScheduler(
    'file-cleanup-scheduler',
    {
      pattern: '0 * * * *',
    },
    {
      name: 'file-cleanup',
      opts: {
        removeOnComplete: true,
      },
    },
  );

  // Register repeatable auto-unsuspend check (every 1 minute)
  await cronQueue.upsertJobScheduler(
    'auto-unsuspend-scheduler',
    {
      pattern: '* * * * *',
    },
    {
      name: 'auto-unsuspend',
      opts: {
        removeOnComplete: true,
      },
    },
  );

  logger.info('✅ BullMQ repeatable cron jobs registered successfully');
};
