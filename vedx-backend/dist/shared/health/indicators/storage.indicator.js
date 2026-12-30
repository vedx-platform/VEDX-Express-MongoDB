import { getProvider } from '../../../infrastructure/storage/storage-provider.factory.js';
import { storageStatus } from '../../observability/metrics.js';
export class StorageHealthIndicator {
    name = 'storage';
    async check() {
        const start = Date.now();
        try {
            const provider = await getProvider();
            if (!provider) {
                storageStatus.set(0);
                return {
                    status: 'down',
                    responseTimeMs: Date.now() - start,
                    message: 'Storage provider could not be initialized',
                };
            }
            storageStatus.set(1);
            return {
                status: 'up',
                responseTimeMs: Date.now() - start,
            };
        }
        catch (err) {
            storageStatus.set(0);
            return {
                status: 'down',
                responseTimeMs: Date.now() - start,
                message: err?.message || 'Storage check failed',
            };
        }
    }
}
