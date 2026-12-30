export const UserStatus = Object.freeze({
  ACTIVE: 'active',
  INACTIVE: 'inactive',
  SUSPENDED: 'suspended',
  BLOCKED: 'blocked',
  DELETED: 'deleted',
} as const);

export type UserStatus = (typeof UserStatus)[keyof typeof UserStatus];
export default UserStatus;
