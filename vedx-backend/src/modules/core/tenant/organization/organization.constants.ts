export {
  OrganizationType,
  OrganizationStatus,
  DeliveryMode,
  DeliveryMode as OrganizationDeliveryMode,
} from './organization.enums.js';

export const ORGANIZATION_CONSTANTS = {
  CACHE_NAMESPACE: 'organization',
  CACHE_TTL_SECONDS: 3600,
  DEFAULT_PAGE_LIMIT: 20,
  MAX_PAGE_LIMIT: 100,
} as const;
