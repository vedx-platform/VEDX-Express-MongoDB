export {
  MembershipStatus,
  MembershipRole,
  MembershipRole as MembershipRoleType,
  EmploymentType,
} from './membership.enums.js';

export const MEMBERSHIP_CONSTANTS = {
  CACHE_NAMESPACE: 'membership',
  CACHE_TTL_SECONDS: 3600,
} as const;
