import { RoleRepository } from './role.repository.js';
import { RoleMapper } from './role.mapper.js';
import { RoleCache } from './role.cache.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import type { CreateRoleInput, UpdateRoleInput } from './role.types.js';
import type {
  RoleResponseDto,
  RoleMiniResponseDto,
  RoleActionResultDto,
  RolePaginatedResponseDto,
} from './role.dto.js';
import type { ListRoleQuery } from './role.schema.js';

export class RoleService {
  static async getById(id: string): Promise<RoleResponseDto> {
    const cached = await RoleCache.get(id);
    if (cached) return cached;

    const role = await RoleRepository.findById(id);
    if (!role) {
      throw new AppError('Role not found', STATUS_CODES.NOT_FOUND);
    }

    const dto = RoleMapper.toDto(role);
    await RoleCache.set(id, dto);
    return dto;
  }

  static async create(input: CreateRoleInput): Promise<RoleResponseDto> {
    const code =
      input.code ||
      `${input.name.toLowerCase().replace(/[^a-z0-9]/g, '')}${Math.floor(100 + Math.random() * 900)}`;

    const role = await RoleRepository.create({
      organizationId: input.organizationId,
      campusId: input.campusId,
      name: input.name,
      code,
      description: input.description,
      attendanceRequired: input.attendanceRequired ?? false,
      permissionsBitmask: input.permissionsBitmask || '0',
      createdBy: input.createdBy,
    });

    const dto = RoleMapper.toDto(role);
    await RoleCache.set(role.id, dto);
    return dto;
  }

  static async update(
    id: string,
    bodyData: UpdateRoleInput,
    authorId?: string,
  ): Promise<RoleResponseDto> {
    const role = await RoleRepository.findById(id);
    if (!role) {
      throw new AppError('Role not found', STATUS_CODES.NOT_FOUND);
    }

    const updated = await RoleRepository.update(id, {
      ...bodyData,
      updatedBy: authorId,
    });
    if (!updated) {
      throw new AppError('Failed to update role', STATUS_CODES.INTERNAL_SERVER_ERROR);
    }

    await RoleCache.invalidate(id);
    return RoleMapper.toDto(updated);
  }

  static async deleteRole(id: string, authorId?: string): Promise<RoleActionResultDto> {
    const role = await RoleRepository.findById(id);
    if (!role) {
      throw new AppError('Role not found', STATUS_CODES.NOT_FOUND);
    }

    await RoleRepository.softDelete(id, authorId);
    await RoleCache.invalidate(id);
    return { success: true, message: 'Role deleted successfully' };
  }

  static async delete(id: string, deletedBy?: string): Promise<void> {
    await this.deleteRole(id, deletedBy);
  }

  static async list(
    options: Partial<ListRoleQuery> & { organizationId?: string } = {},
  ): Promise<RolePaginatedResponseDto> {
    const { data, nextCursor } = await RoleRepository.findPaginated({
      ...options,
      limit: options.limit ? Number(options.limit) : 20,
    });
    return {
      data: data.map(RoleMapper.toDto),
      nextCursor,
    };
  }

  static async listMini(organizationId?: string): Promise<RoleMiniResponseDto[]> {
    const roles = organizationId ? await RoleRepository.findByOrganizationId(organizationId) : [];
    return roles.map(RoleMapper.toMiniDto);
  }

  static async getMiniById(
    idOrIds: string | string[],
  ): Promise<RoleMiniResponseDto | Record<string, RoleMiniResponseDto> | null> {
    if (Array.isArray(idOrIds)) {
      const rows = await RoleRepository.findByIds(idOrIds);
      const result: Record<string, RoleMiniResponseDto> = {};
      for (const r of rows) {
        result[r.id] = RoleMapper.toMiniDto(r);
      }
      return result;
    } else {
      const r = await RoleRepository.findById(idOrIds);
      if (!r) return null;
      return RoleMapper.toMiniDto(r);
    }
  }
}
