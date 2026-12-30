// ── Response DTOs ────────────────────────────────────────────────────────────
// Mini-DTO fields are typed as Record<string, unknown> for flexible populated entity payloads.

export interface PermissionCheckDto {
  hasAccess: boolean;
  userBitmask: string;
  requiredBitmask: string;
}

export interface UserPermissionsResponseDto {
  id: string;
  user: Record<string, unknown>;
  global: string;
  organizationPermissions: Array<{
    organization: Record<string, unknown>;
    permissions: string;
  }>;
  memberships: Array<{
    membership: Record<string, unknown>;
    organization: Record<string, unknown>;
    campus: Record<string, unknown>;
    role: Record<string, unknown> | null;
    permissions: string;
    computed: string;
  }>;
  updatedAt: string;
}

export interface GlobalPermissionsResponseDto {
  permissions: string;
}

export interface OrganizationPermissionsResponseDto {
  permissions: string;
}

export interface MembershipPermissionsResponseDto {
  permissions: string;
}
