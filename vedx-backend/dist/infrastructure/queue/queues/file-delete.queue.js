import { Queue } from 'bullmq';
import { createQueueRedisConnection } from '../queue.config.js';
import { instrumentQueue } from '../../../shared/observability/index.js';
export const FILE_DELETE_QUEUE_NAME = 'file-delete';
export const fileDeleteQueue = new Queue(FILE_DELETE_QUEUE_NAME, {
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
export const closeFileDeleteQueue = async () => {
    await fileDeleteQueue.close();
};
