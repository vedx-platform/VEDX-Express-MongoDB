import { Worker } from 'bullmq';
import { createQueueRedisConnection } from '../queue.config.js';
import { FILE_DELETE_QUEUE_NAME, FileDeleteJobData } from '../queues/file-delete.queue.js';
import { storageService } from '../../storage/index.js';
import { logger, instrumentWorker } from '../../../shared/observability/index.js';

let fileDeleteWorker: Worker<FileDeleteJobData> | null = null;

export const startDeleteFileWorker = (): Worker<FileDeleteJobData> => {
  if (fileDeleteWorker) return fileDeleteWorker;

  logger.info('👷 Starting BullMQ File Delete Worker...');

  fileDeleteWorker = new Worker<FileDeleteJobData>(
    FILE_DELETE_QUEUE_NAME,
    async (job) => {
      const { key } = job.data;
      logger.info({ jobId: job.id, key }, `🗑️ BullMQ Worker deleting file key="${key}"`);
      await storageService.deleteFile(key);
    },
    {
      connection: createQueueRedisConnection(),
      concurrency: 5,
    },
  );

  instrumentWorker(fileDeleteWorker);

  return fileDeleteWorker;
};

export const stopDeleteFileWorker = async (): Promise<void> => {
  if (fileDeleteWorker) {
    logger.info('👷 Stopping BullMQ File Delete Worker...');
    await fileDeleteWorker.close();
    fileDeleteWorker = null;
  }
};
