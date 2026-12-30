import { StorageProvider } from '../../config/env.types.js';

export { StorageProvider };

export const STORAGE_PROTECTED_PREFIXES = {
  SYSTEM_SEED: 'system/seed/',
} as const;

export default StorageProvider;
