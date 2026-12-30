import { getQueryClient } from '../../../bootstrap/database.bootstrap.js';
import { databaseStatus } from '../../observability/metrics.js';
import { IHealthIndicator, HealthIndicatorResult } from '../health.types.js';

export class DatabaseHealthIndicator implements IHealthIndicator {
  readonly name = 'database';

  async check(): Promise<HealthIndicatorResult> {
    const start = Date.now();
    try {
      const client = getQueryClient();
      if (!client) {
        databaseStatus.set(0);
        return {
          status: 'down',
          responseTimeMs: Date.now() - start,
          message: 'Database client is not initialized',
        };
      }

      await client`SELECT 1`;
      databaseStatus.set(1);
      return {
        status: 'up',
        responseTimeMs: Date.now() - start,
      };
    } catch (err: any) {
      databaseStatus.set(0);
      return {
        status: 'down',
        responseTimeMs: Date.now() - start,
        message: err?.message || 'Database ping failed',
      };
    }
  }
}
