import { Histogram, Counter, Gauge } from 'prom-client';
import type { Queue, Worker } from 'bullmq';
import { metricsRegistry } from './metrics.js';
import logger from './logger.js';

export const queueJobDuration = new Histogram({
  name: 'vedx_bullmq_job_duration_seconds',
  help: 'Processing duration of BullMQ jobs in seconds',
  labelNames: ['queue', 'job_name', 'status'] as const,
  buckets: [0.01, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5, 10, 30, 60],
  registers: [metricsRegistry],
});

export const queueJobFailuresTotal = new Counter({
  name: 'vedx_bullmq_job_failures_total',
  help: 'Total count of failed BullMQ jobs',
  labelNames: ['queue', 'job_name'] as const,
  registers: [metricsRegistry],
});

export const queueJobRetriesTotal = new Counter({
  name: 'vedx_bullmq_job_retries_total',
  help: 'Total count of retried BullMQ jobs',
  labelNames: ['queue', 'job_name'] as const,
  registers: [metricsRegistry],
});

export const queueDepth = new Gauge({
  name: 'vedx_bullmq_queue_depth',
  help: 'Number of jobs in queue by state',
  labelNames: ['queue', 'state'] as const,
  registers: [metricsRegistry],
});

const monitoredQueues: Queue[] = [];

/**
 * Register a BullMQ queue for depth and backlog metric collection.
 */
export function instrumentQueue(queue: Queue): void {
  monitoredQueues.push(queue);
}

/**
 * Attach event listeners to a BullMQ worker for automatic latency, failure, and retry metrics.
 */
export function instrumentWorker(worker: Worker): void {
  const queueName = worker.name;

  worker.on('completed', (job) => {
    const duration =
      job.finishedOn && job.processedOn ? (job.finishedOn - job.processedOn) / 1000 : 0;
    queueJobDuration.observe(
      { queue: queueName, job_name: job.name, status: 'completed' },
      duration,
    );
    logger.debug(
      `Job ${job.id} [${job.name}] in queue ${queueName} completed in ${duration.toFixed(3)}s`,
    );
  });

  worker.on('failed', (job, err) => {
    if (job) {
      const duration =
        job.finishedOn && job.processedOn ? (job.finishedOn - job.processedOn) / 1000 : 0;
      queueJobDuration.observe(
        { queue: queueName, job_name: job.name, status: 'failed' },
        duration,
      );
      queueJobFailuresTotal.inc({ queue: queueName, job_name: job.name });

      if (job.attemptsMade < (job.opts.attempts || 1)) {
        queueJobRetriesTotal.inc({ queue: queueName, job_name: job.name });
      }

      logger.error(
        { err, queue: queueName, jobId: job.id, jobName: job.name, attemptsMade: job.attemptsMade },
        `Job ${job.id} [${job.name}] in queue ${queueName} failed: ${err.message}`,
      );
    } else {
      logger.error({ err, queue: queueName }, `Worker error in queue ${queueName}: ${err.message}`);
    }
  });

  worker.on('error', (err) => {
    logger.error(
      { err, queue: queueName },
      `Unhandled worker error in queue ${queueName}: ${err.message}`,
    );
  });
}

/**
 * Query and update queue depths across all registered queues.
 */
export async function updateQueueDepths(): Promise<void> {
  for (const queue of monitoredQueues) {
    try {
      const counts = await queue.getJobCounts(
        'waiting',
        'active',
        'delayed',
        'failed',
        'completed',
      );
      queueDepth.set({ queue: queue.name, state: 'waiting' }, counts.waiting);
      queueDepth.set({ queue: queue.name, state: 'active' }, counts.active);
      queueDepth.set({ queue: queue.name, state: 'delayed' }, counts.delayed);
      queueDepth.set({ queue: queue.name, state: 'failed' }, counts.failed);
    } catch (error) {
      logger.warn(
        { error, queue: queue.name },
        `Failed to fetch job counts for queue ${queue.name}`,
      );
    }
  }
}
