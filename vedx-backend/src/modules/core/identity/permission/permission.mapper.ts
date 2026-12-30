import type { PermissionRow } from '../../../../db/schema/role.schema.js';
import type {
  PermissionCheckResult,
  UserPermissions,
  MembershipPermissionItem,
} from './permission.types.js';
import type { PermissionCheckDto } from './permission.dto.js';

export class PermissionMapper {
  static toCheckDto(result: PermissionCheckResult, requiredBitmask: string): PermissionCheckDto {
    return {
      hasAccess: result.hasAccess,
      userBitmask: result.bitmask,
      requiredBitmask,
    };
  }

  static toUserPermissions(row: PermissionRow): UserPermissions {
    return {
      id: row.id,
      userId: row.userId,
      global: row.global,
      organizationPermissions: row.organizationPermissions ?? {},
      memberships: (row.memberships as MembershipPermissionItem[]) ?? [],
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    };
  }
}

export default PermissionMapper;
