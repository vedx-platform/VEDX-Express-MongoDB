import config from '../../config/index.js';
import { logger } from '../../shared/observability/index.js';
import { StorageProvider } from './storage.constants.js';
import { S3CompatibleAdapter } from './s3-compatible.adapter.js';
let cachedProvider = null;
export function createStorageProvider() {
    const provider = config.storageProvider;
    switch (provider) {
        case StorageProvider.R2:
        case StorageProvider.S3:
        case StorageProvider.GCP:
            return new S3CompatibleAdapter();
        default:
            throw new Error(`Unsupported storage provider: "${provider}". Supported providers: ${Object.values(StorageProvider).join(', ')}.`);
    }
}
export async function getProvider() {
    if (cachedProvider) {
        return cachedProvider;
    }
    cachedProvider = createStorageProvider();
    logger.info(`Storage provider initialized: ${config.storageProvider.toUpperCase()}`);
    return cachedProvider;
}
