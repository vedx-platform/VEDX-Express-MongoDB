import { Queue } from 'bullmq';
import { createQueueRedisConnection } from '../queue.config.js';
import { instrumentQueue } from '../../../shared/observability/index.js';

export interface FileDeleteJobData {
  key: string;
}

export const FILE_DELETE_QUEUE_NAME = 'file-delete';

export const fileDeleteQueue = new Queue<FileDeleteJobData>(FILE_DELETE_QUEUE_NAME, {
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

instrumentQueue(fileDeleteQueue);

export const closeFileDeleteQueue = async (): Promise<void> => {
  await fileDeleteQueue.close();
};
