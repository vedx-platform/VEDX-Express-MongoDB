import { Queue } from 'bullmq';
import { createQueueRedisConnection } from '../queue.config.js';
import { instrumentQueue } from '../../../shared/observability/index.js';
export const FILE_PROCESS_QUEUE_NAME = 'file-process';
export const fileProcessQueue = new Queue(FILE_PROCESS_QUEUE_NAME, {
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
export const enqueueFileProcess = async (data) => {
    await fileProcessQueue.add('process-file', data);
};
export const closeFileProcessQueue = async () => {
    await fileProcessQueue.close();
};
