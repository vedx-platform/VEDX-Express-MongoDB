import config from '../../config/index.js';
import { logger } from '../../shared/observability/index.js';
import { StorageProvider } from './storage.constants.js';
import { S3CompatibleAdapter } from './s3-compatible.adapter.js';
import type { IStorageAdapter } from './storage.types.js';

let cachedProvider: IStorageAdapter | null = null;

export function createStorageProvider(): IStorageAdapter {
  const provider = config.storageProvider;

  switch (provider) {
    case StorageProvider.R2:
    case StorageProvider.S3:
    case StorageProvider.GCP:
      return new S3CompatibleAdapter();
    default:
      throw new Error(
        `Unsupported storage provider: "${provider}". Supported providers: ${Object.values(StorageProvider).join(', ')}.`,
      );
  }
}

export async function getProvider(): Promise<IStorageAdapter> {
  if (cachedProvider) {
    return cachedProvider;
  }

  cachedProvider = createStorageProvider();
  logger.info(`Storage provider initialized: ${config.storageProvider.toUpperCase()}`);
  return cachedProvider;
}
