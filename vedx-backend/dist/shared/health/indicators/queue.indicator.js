import { fileDeleteQueue } from '../../../infrastructure/queue/queues/file-delete.queue.js';
import { queueStatus } from '../../observability/metrics.js';
export class QueueHealthIndicator {
    name = 'bullmq';
    async check() {
        const start = Date.now();
        try {
            // Querying queue state verifies BullMQ Redis connectivity and readiness
            await fileDeleteQueue.isPaused();
            queueStatus.set(1);
            return {
                status: 'up',
                responseTimeMs: Date.now() - start,
            };
        }
        catch (err) {
            queueStatus.set(0);
            return {
                status: 'down',
                responseTimeMs: Date.now() - start,
                message: err?.message || 'Queue check failed',
            };
        }
    }
}
