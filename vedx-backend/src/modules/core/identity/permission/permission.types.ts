import type { PermissionRow, PermissionInsert } from '../../../../db/schema/role.schema.js';
import type { AuthContext } from '../../../../shared/middleware/auth.middleware.js';
import type {
  CheckPermissionInput,
  GetPermissionParams,
  SetGlobalPermissionsBody,
  OrganizationPermissionsParams,
  SetOrganizationPermissionsBody,
  MembershipPermissionsParams,
  SetMembershipPermissionsBody,
} from './permission.schema.js';

export type {
  PermissionRow,
  PermissionInsert,
  CheckPermissionInput,
  GetPermissionParams,
  SetGlobalPermissionsBody,
  OrganizationPermissionsParams,
  SetOrganizationPermissionsBody,
  MembershipPermissionsParams,
  SetMembershipPermissionsBody,
};

// ── Engine types ─────────────────────────────────────────────────────────────

export interface ResolveResult {
  allowed: boolean;
  scope: bigint;
}

export interface ComputeEffectiveOpts {
  global?: string | null;
  organizationPermissions?: Record<string, string> | Map<string, string> | null;
  membershipPermissions?: string | null;
  organizationId?: string | null;
}

// ── Permission context attached to request ───────────────────────────────────

export interface PermissionContext {
  allowed: boolean;
  scope: bigint;
  bit: number;
  grantedFor?: string;
}

export interface CheckAccessContext {
  permission?: PermissionContext;
  auth?: AuthContext;
}

export interface AuthorizeOptions {
  organizationParam?: string | null;
}

// ── Validation types ─────────────────────────────────────────────────────────

export interface ValidationResult {
  valid: boolean;
  validCount: number;
  errorCount: number;
  errorPermissionsMask: string;
}

export interface PermissionCheckInput {
  userBitmask?: string | number | bigint;
  requiredBitmask?: string | number | bigint;
  permissions?: string | number | bigint;
  requiredBit?: string | number | bigint;
}

export interface PermissionCheckResult {
  hasAccess: boolean;
  bitmask: string;
}

// ── Permission domain types ──────────────────────────────────────────────────

export interface MembershipPermissionItem {
  membershipId: string;
  organizationId: string;
  campusId: string;
  roleId: string;
  permissions: string;
  computed: string;
}

export interface UserPermissions {
  id: string;
  userId: string;
  global: string;
  organizationPermissions: Record<string, string>;
  memberships: MembershipPermissionItem[];
  createdAt: Date | string;
  updatedAt: Date | string;
}

export interface MembershipParam {
  id: string;
  membershipId?: string | null;
  organizationId: string;
  campusId: string;
  roleId: string;
  permissions?: string | null;
}
