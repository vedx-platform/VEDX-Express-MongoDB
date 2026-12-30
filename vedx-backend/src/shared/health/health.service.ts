import config from '../../config/index.js';
import { HealthCheckResponse, HealthIndicatorResult, IHealthIndicator } from './health.types.js';
import { DatabaseHealthIndicator } from './indicators/database.indicator.js';
import { RedisHealthIndicator } from './indicators/redis.indicator.js';
import { StorageHealthIndicator } from './indicators/storage.indicator.js';
import { QueueHealthIndicator } from './indicators/queue.indicator.js';
import { updateQueueDepths } from '../observability/index.js';

export class HealthService {
  private readonly indicators: IHealthIndicator[] = [
    new DatabaseHealthIndicator(),
    new RedisHealthIndicator(),
    new StorageHealthIndicator(),
    new QueueHealthIndicator(),
  ];

  getLiveness(): HealthCheckResponse {
    return {
      status: 'healthy',
      timestamp: new Date().toISOString(),
      uptimeSeconds: Math.floor(process.uptime()),
    };
  }

  async getReadiness(): Promise<HealthCheckResponse> {
    const timeoutMs = config.healthCheckTimeoutMs || 5000;

    // Concurrently trigger queue depth update for Prometheus metrics
    updateQueueDepths().catch(() => {});

    const checkPromises = this.indicators.map(async (indicator) => {
      try {
        const timeoutPromise = new Promise<HealthIndicatorResult>((_, reject) =>
          setTimeout(() => reject(new Error(`Timeout after ${timeoutMs}ms`)), timeoutMs),
        );
        const result = await Promise.race([indicator.check(), timeoutPromise]);
        return { name: indicator.name, result };
      } catch (err: any) {
        return {
          name: indicator.name,
          result: {
            status: 'down' as const,
            responseTimeMs: timeoutMs,
            message: err.message || 'Check failed',
          },
        };
      }
    });

    const results = await Promise.all(checkPromises);
    const checks: Record<string, HealthIndicatorResult> = {};
    let allHealthy = true;

    for (const { name, result } of results) {
      checks[name] = result;
      if (result.status !== 'up') {
        allHealthy = false;
      }
    }

    return {
      status: allHealthy ? 'healthy' : 'unhealthy',
      timestamp: new Date().toISOString(),
      uptimeSeconds: Math.floor(process.uptime()),
      checks,
    };
  }
}

export const healthService = new HealthService();
