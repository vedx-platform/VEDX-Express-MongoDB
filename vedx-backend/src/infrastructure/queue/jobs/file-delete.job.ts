import { fileDeleteQueue } from '../queues/file-delete.queue.js';
import { logger } from '../../../shared/observability/index.js';

/**
 * Enqueue a storage key for physical deletion using BullMQ.
 */
export async function enqueueFileDelete(key: string): Promise<void> {
  try {
    const job = await fileDeleteQueue.add('delete-file', { key });
    logger.info({ jobId: job.id, key }, `📋 BullMQ delete job enqueued for key="${key}"`);
  } catch (error) {
    logger.error({ err: error, key }, `❌ Failed to enqueue BullMQ delete job for key="${key}"`);
  }
}
