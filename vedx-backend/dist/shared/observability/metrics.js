import client, { Registry, Histogram, Counter, Gauge } from 'prom-client';
import config from '../../config/index.js';
export const metricsRegistry = new Registry();
// Enable default runtime & process metrics with prefix
if (config.metricsEnabled) {
    client.collectDefaultMetrics({
        register: metricsRegistry,
        prefix: 'vedx_',
    });
}
// HTTP Metrics
export const httpRequestDuration = new Histogram({
    name: 'vedx_http_request_duration_seconds',
    help: 'Duration of HTTP requests in seconds',
    labelNames: ['method', 'route', 'status_code'],
    buckets: [0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5, 10],
    registers: [metricsRegistry],
});
export const httpRequestsTotal = new Counter({
    name: 'vedx_http_requests_total',
    help: 'Total number of HTTP requests processed',
    labelNames: ['method', 'route', 'status_code'],
    registers: [metricsRegistry],
});
export const httpActiveRequests = new Gauge({
    name: 'vedx_http_active_requests',
    help: 'Number of active HTTP requests currently being handled',
    labelNames: ['method'],
    registers: [metricsRegistry],
});
// Infrastructure & Dependency Health Status Metrics
export const databaseStatus = new Gauge({
    name: 'vedx_database_status',
    help: 'Database connection status (1 = healthy, 0 = unhealthy)',
    registers: [metricsRegistry],
});
export const redisStatus = new Gauge({
    name: 'vedx_redis_status',
    help: 'Redis connection status (1 = healthy, 0 = unhealthy)',
    registers: [metricsRegistry],
});
export const storageStatus = new Gauge({
    name: 'vedx_storage_status',
    help: 'Storage provider connectivity status (1 = healthy, 0 = unhealthy)',
    registers: [metricsRegistry],
});
export const queueStatus = new Gauge({
    name: 'vedx_queue_status',
    help: 'BullMQ queue connection status (1 = healthy, 0 = unhealthy)',
    registers: [metricsRegistry],
});
export default {
    registry: metricsRegistry,
    httpRequestDuration,
    httpRequestsTotal,
    httpActiveRequests,
    databaseStatus,
    redisStatus,
    storageStatus,
    queueStatus,
};
