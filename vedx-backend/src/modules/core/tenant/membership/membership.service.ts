import { MembershipRepository } from './membership.repository.js';
import { MembershipMapper } from './membership.mapper.js';
import { MembershipCache } from './membership.cache.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import { PermissionService } from '../../identity/permission/index.js';
import { MembershipStatus, MembershipRoleType } from './membership.constants.js';
import type { CreateMembershipInput, UpdateMembershipInput } from './membership.types.js';
import type {
  MembershipResponseDto,
  MembershipMiniResponseDto,
  MembershipActionResultDto,
  MembershipPaginatedResponseDto,
} from './membership.dto.js';
import type { ListMembershipQuery } from './membership.schema.js';

export class MembershipService {
  static async getById(id: string): Promise<MembershipResponseDto> {
    const cached = await MembershipCache.get(id);
    if (cached) return cached;

    const membership = await MembershipRepository.findById(id);
    if (!membership) {
      throw new AppError('Membership not found', STATUS_CODES.NOT_FOUND);
    }

    const dto = MembershipMapper.toDto(membership);
    await MembershipCache.set(id, dto);
    return dto;
  }

  static async create(input: CreateMembershipInput): Promise<MembershipResponseDto> {
    const existing = await MembershipRepository.findByUserAndOrganization(
      input.userId,
      input.organizationId,
    );
    if (existing.some((e) => e.campusId === input.campusId)) {
      throw new AppError(
        'User already has a membership in this organization/campus',
        STATUS_CODES.CONFLICT,
      );
    }

    const membership = await MembershipRepository.create({
      userId: input.userId,
      organizationId: input.organizationId,
      campusId: input.campusId,
      roleId: input.roleId,
      roleType: (input.roleType as any) || MembershipRoleType.STUDENT,
      employmentType: input.employmentType as any,
      joiningDate: input.joiningDate,
      status: (input.status as any) || MembershipStatus.ACTIVE,
      createdBy: input.createdBy,
    });

    try {
      await PermissionService.addMembership(membership.userId, {
        id: membership.id,
        organizationId: membership.organizationId,
        campusId: membership.campusId,
        roleId: membership.roleId,
      });
    } catch {
      // Permission sync is non-blocking
    }

    const dto = MembershipMapper.toDto(membership);
    await MembershipCache.set(membership.id, dto);
    return dto;
  }

  static async update(
    id: string,
    updateBody: UpdateMembershipInput,
    authorId?: string,
  ): Promise<MembershipResponseDto> {
    const membership = await MembershipRepository.findById(id);
    if (!membership) {
      throw new AppError('Membership not found', STATUS_CODES.NOT_FOUND);
    }

    const updated = await MembershipRepository.update(id, {
      ...updateBody,
      roleType: updateBody.roleType as any,
      status: updateBody.status as any,
      employmentType: updateBody.employmentType as any,
      updatedBy: authorId,
    });
    if (!updated) {
      throw new AppError('Failed to update membership', STATUS_CODES.INTERNAL_SERVER_ERROR);
    }

    await MembershipCache.invalidate(id);
    return MembershipMapper.toDto(updated);
  }

  static async invalidate(id: string): Promise<void> {
    await MembershipCache.invalidate(id);
  }

  static async getMyActiveMemberships(userId: string): Promise<MembershipResponseDto[]> {
    const list = await MembershipRepository.findByUserId(userId);
    return list
      .filter((membership) => membership.status === MembershipStatus.ACTIVE)
      .map(MembershipMapper.toDto);
  }

  static async listPendingInvitations(userId: string): Promise<MembershipResponseDto[]> {
    const list = await MembershipRepository.findByUserId(userId);
    return list
      .filter((membership) => membership.status === MembershipStatus.PENDING)
      .map(MembershipMapper.toDto);
  }

  static async acceptInvitation(id: string, userId: string): Promise<MembershipResponseDto | null> {
    const membership = await MembershipRepository.findById(id);
    if (!membership || membership.userId !== userId)
      throw new AppError('Invitation not found', STATUS_CODES.NOT_FOUND);

    const updated = await MembershipRepository.update(id, { status: MembershipStatus.ACTIVE });
    await MembershipCache.invalidate(id);
    return updated ? MembershipMapper.toDto(updated) : null;
  }

  static async rejectInvitation(
    id: string,
    userId: string,
    _reason?: string,
  ): Promise<MembershipResponseDto | null> {
    const membership = await MembershipRepository.findById(id);
    if (!membership || membership.userId !== userId)
      throw new AppError('Invitation not found', STATUS_CODES.NOT_FOUND);

    const updated = await MembershipRepository.update(id, { status: MembershipStatus.REJECTED });
    await MembershipCache.invalidate(id);
    return updated ? MembershipMapper.toDto(updated) : null;
  }

  static async list(
    options: Partial<ListMembershipQuery> & { organizationId?: string } = {},
  ): Promise<MembershipPaginatedResponseDto> {
    const { data, nextCursor } = await MembershipRepository.findPaginated({
      ...options,
      status: options.status as any,
      limit: options.limit ? Number(options.limit) : 20,
    });
    return {
      data: data.map(MembershipMapper.toDto),
      nextCursor,
    };
  }

  static async activate(id: string): Promise<MembershipResponseDto | null> {
    const updated = await MembershipRepository.update(id, { status: MembershipStatus.ACTIVE });
    await MembershipCache.invalidate(id);
    return updated ? MembershipMapper.toDto(updated) : null;
  }

  static async reject(id: string, _reason?: string): Promise<MembershipResponseDto | null> {
    const updated = await MembershipRepository.update(id, { status: MembershipStatus.REJECTED });
    await MembershipCache.invalidate(id);
    return updated ? MembershipMapper.toDto(updated) : null;
  }

  static async suspend(id: string, _reason?: string): Promise<MembershipResponseDto | null> {
    const updated = await MembershipRepository.update(id, { status: MembershipStatus.SUSPENDED });
    await MembershipCache.invalidate(id);
    return updated ? MembershipMapper.toDto(updated) : null;
  }

  static async revoke(id: string, _reason?: string): Promise<MembershipResponseDto | null> {
    const updated = await MembershipRepository.update(id, { status: MembershipStatus.REVOKED });
    await MembershipCache.invalidate(id);
    try {
      await PermissionService.removeMembership(id);
    } catch {
      // non-blocking
    }
    return updated ? MembershipMapper.toDto(updated) : null;
  }

  static async updateRole(
    id: string,
    roleId: string,
    _reason?: string,
  ): Promise<MembershipResponseDto | null> {
    const updated = await MembershipRepository.update(id, { roleId });
    await MembershipCache.invalidate(id);
    return updated ? MembershipMapper.toDto(updated) : null;
  }

  static async listByCampus(campusId: string): Promise<MembershipResponseDto[]> {
    const list = await MembershipRepository.findByCampusId(campusId);
    return list.map(MembershipMapper.toDto);
  }

  static async listMini(organizationId?: string): Promise<MembershipMiniResponseDto[]> {
    const list = organizationId
      ? await MembershipRepository.findByOrganizationId(organizationId)
      : [];
    return list.map(MembershipMapper.toMiniDto);
  }

  static async getMiniById(
    idOrIds: string | string[],
  ): Promise<MembershipMiniResponseDto | Record<string, MembershipMiniResponseDto> | null> {
    if (Array.isArray(idOrIds)) {
      if (!idOrIds.length) return {};
      const rows = await MembershipRepository.findByIds(idOrIds);
      const result: Record<string, MembershipMiniResponseDto> = {};
      for (const row of rows) {
        result[row.id] = MembershipMapper.toMiniDto(row);
      }
      return result;
    }

    const membership = await MembershipRepository.findById(idOrIds);
    if (!membership) return null;
    return MembershipMapper.toMiniDto(membership);
  }

  static async deleteMembership(
    id: string,
    authorId?: string,
    _reason?: string,
  ): Promise<MembershipActionResultDto> {
    const membership = await MembershipRepository.findById(id);
    if (!membership) {
      throw new AppError('Membership not found', STATUS_CODES.NOT_FOUND);
    }

    await MembershipRepository.softDelete(id, authorId);
    await MembershipCache.invalidate(id);
    try {
      await PermissionService.removeMembership(id);
    } catch {
      // non-blocking
    }
    return { success: true, message: 'Membership deleted successfully' };
  }

  static async delete(id: string, deletedBy: string): Promise<void> {
    await this.deleteMembership(id, deletedBy);
  }
}
