export const UserRole = Object.freeze({
  SUPER_ADMIN: 'super_admin',
  VEDX_EMPLOYEE: 'vedx_employee',
  VEDX_USER: 'vedx_user',
} as const);

export type UserRole = (typeof UserRole)[keyof typeof UserRole];
export default UserRole;
