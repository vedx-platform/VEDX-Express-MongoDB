export * from './user.enums.js';

export const USER_CONSTANTS = {
  CACHE_NAMESPACE: 'user',
  CACHE_TTL_SECONDS: 3600,
  DEFAULT_PAGE_SIZE: 20,
  MAX_PAGE_SIZE: 100,
} as const;
