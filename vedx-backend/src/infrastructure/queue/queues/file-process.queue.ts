import { Queue } from 'bullmq';
import { createQueueRedisConnection } from '../queue.config.js';
import { instrumentQueue } from '../../../shared/observability/index.js';
import { OwnerScope, FilePurpose } from '../../../modules/core/platform/file/file.constants.js';

export interface FileProcessJobData {
  fileId: string;
  storageKey: string;
  originalName: string;
  extension: string;
  mimeType: string;
  purpose: FilePurpose;
  ownerScope: OwnerScope;
  ownerId: string;
}

export const FILE_PROCESS_QUEUE_NAME = 'file-process';

export const fileProcessQueue = new Queue<FileProcessJobData>(FILE_PROCESS_QUEUE_NAME, {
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

instrumentQueue(fileProcessQueue);

export const enqueueFileProcess = async (data: FileProcessJobData): Promise<void> => {
  await fileProcessQueue.add('process-file', data);
};

export const closeFileProcessQueue = async (): Promise<void> => {
  await fileProcessQueue.close();
};
