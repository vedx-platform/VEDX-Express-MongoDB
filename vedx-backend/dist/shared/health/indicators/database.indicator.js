import { getQueryClient } from '../../../bootstrap/database.bootstrap.js';
import { databaseStatus } from '../../observability/metrics.js';
export class DatabaseHealthIndicator {
    name = 'database';
    async check() {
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
            await client `SELECT 1`;
            databaseStatus.set(1);
            return {
                status: 'up',
                responseTimeMs: Date.now() - start,
            };
        }
        catch (err) {
            databaseStatus.set(0);
            return {
                status: 'down',
                responseTimeMs: Date.now() - start,
                message: err?.message || 'Database ping failed',
            };
        }
    }
}
