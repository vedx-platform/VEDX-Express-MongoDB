import { fileDeleteQueue } from '../../../infrastructure/queue/queues/file-delete.queue.js';
import { queueStatus } from '../../observability/metrics.js';
import { IHealthIndicator, HealthIndicatorResult } from '../health.types.js';

export class QueueHealthIndicator implements IHealthIndicator {
  readonly name = 'bullmq';

  async check(): Promise<HealthIndicatorResult> {
    const start = Date.now();
    try {
      // Querying queue state verifies BullMQ Redis connectivity and readiness
      await fileDeleteQueue.isPaused();

      queueStatus.set(1);
      return {
        status: 'up',
        responseTimeMs: Date.now() - start,
      };
    } catch (err: any) {
      queueStatus.set(0);
      return {
        status: 'down',
        responseTimeMs: Date.now() - start,
        message: err?.message || 'Queue check failed',
      };
    }
  }
}
