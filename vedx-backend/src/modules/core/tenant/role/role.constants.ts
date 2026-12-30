export enum Role {
  ORGANIZATION_ADMIN = 'organization_admin',
  CAMPUS_ADMIN = 'campus_admin',
  PRINCIPAL = 'principal',
  TEACHER = 'teacher',
  DRIVER = 'driver',
  ACCOUNTANT = 'accountant',
  LIBRARIAN = 'librarian',
  STAFF = 'staff',
  STUDENT = 'student',
}

export const ROLE_CONSTANTS = {
  CACHE_NAMESPACE: 'role',
  CACHE_TTL_SECONDS: 3600,
} as const;
