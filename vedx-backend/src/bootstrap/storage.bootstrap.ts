import config from '../config/index.js';
import { logger } from '../shared/observability/index.js';

export default async (): Promise<void> => {
  const provider = config.storageProvider;
  logger.info(`☁️  Storage provider configured: ${provider}`);

  // Eagerly initialise the provider to fail fast on misconfiguration
  const { getProvider } = await import('../infrastructure/storage/index.js');
  await getProvider();
};
