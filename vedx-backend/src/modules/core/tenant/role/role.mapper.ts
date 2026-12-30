import type { RoleRow } from './role.types.js';
import type { RoleResponseDto, RoleMiniResponseDto } from './role.dto.js';

export class RoleMapper {
  static toDto(role: RoleRow): RoleResponseDto {
    return {
      id: role.id,
      organizationId: role.organizationId,
      campusId: role.campusId,
      name: role.name,
      code: role.code,
      description: role.description,
      attendanceRequired: role.attendanceRequired,
      permissionsBitmask: role.permissionsBitmask,
      createdAt: role.createdAt.toISOString(),
    };
  }

  static toMiniDto(
    role:
      | RoleRow
      | { id?: string; name?: string; code?: string; category?: string }
      | string
      | null
      | undefined,
  ): RoleMiniResponseDto {
    if (!role) {
      return { id: '', name: '', code: '' };
    }
    if (typeof role === 'string') {
      return { id: role, name: '', code: '' };
    }
    const idVal = 'id' in role && role.id ? String(role.id) : '';
    return {
      id: idVal,
      name: role.name || '',
      code: role.code || '',
      category: 'category' in role ? role.category : undefined,
    };
  }
}

export const toRoleMiniDTO = RoleMapper.toMiniDto;
export const toRoleDTO = RoleMapper.toDto;
