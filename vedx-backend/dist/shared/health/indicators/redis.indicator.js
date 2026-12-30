import { redis } from '../../../bootstrap/redis.bootstrap.js';
import { redisStatus } from '../../observability/metrics.js';
export class RedisHealthIndicator {
    name = 'redis';
    async check() {
        const start = Date.now();
        try {
            if (redis.status !== 'ready' && redis.status !== 'connect') {
                redisStatus.set(0);
                return {
                    status: 'down',
                    responseTimeMs: Date.now() - start,
                    message: `Redis connection state is "${redis.status}"`,
                };
            }
            const pong = await redis.ping();
            if (pong !== 'PONG') {
                redisStatus.set(0);
                return {
                    status: 'down',
                    responseTimeMs: Date.now() - start,
                    message: `Unexpected ping response: ${pong}`,
                };
            }
            redisStatus.set(1);
            return {
                status: 'up',
                responseTimeMs: Date.now() - start,
            };
        }
        catch (err) {
            redisStatus.set(0);
            return {
                status: 'down',
                responseTimeMs: Date.now() - start,
                message: err?.message || 'Redis ping failed',
            };
        }
    }
}
