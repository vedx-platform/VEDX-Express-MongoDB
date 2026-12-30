import { MembershipRepository } from './membership.repository.js';
import { MembershipMapper } from './membership.mapper.js';
import { MembershipCache } from './membership.cache.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import { PermissionService } from '../../identity/permission/index.js';
import { MembershipStatus, MembershipRoleType } from './membership.constants.js';
export class MembershipService {
    static async getById(id) {
        const cached = await MembershipCache.get(id);
        if (cached)
            return cached;
        const membership = await MembershipRepository.findById(id);
        if (!membership) {
            throw new AppError('Membership not found', STATUS_CODES.NOT_FOUND);
        }
        const dto = MembershipMapper.toDto(membership);
        await MembershipCache.set(id, dto);
        return dto;
    }
    static async create(input) {
        const existing = await MembershipRepository.findByUserAndOrganization(input.userId, input.organizationId);
        if (existing.some((e) => e.campusId === input.campusId)) {
            throw new AppError('User already has a membership in this organization/campus', STATUS_CODES.CONFLICT);
        }
        const membership = await MembershipRepository.create({
            userId: input.userId,
            organizationId: input.organizationId,
            campusId: input.campusId,
            roleId: input.roleId,
            roleType: input.roleType || MembershipRoleType.STUDENT,
            employmentType: input.employmentType,
            joiningDate: input.joiningDate,
            status: input.status || MembershipStatus.ACTIVE,
            createdBy: input.createdBy,
        });
        try {
            await PermissionService.addMembership(membership.userId, {
                id: membership.id,
                organizationId: membership.organizationId,
                campusId: membership.campusId,
                roleId: membership.roleId,
            });
        }
        catch {
            // Permission sync is non-blocking
        }
        const dto = MembershipMapper.toDto(membership);
        await MembershipCache.set(membership.id, dto);
        return dto;
    }
    static async update(id, updateBody, authorId) {
        const membership = await MembershipRepository.findById(id);
        if (!membership) {
            throw new AppError('Membership not found', STATUS_CODES.NOT_FOUND);
        }
        const updated = await MembershipRepository.update(id, {
            ...updateBody,
            roleType: updateBody.roleType,
            status: updateBody.status,
            employmentType: updateBody.employmentType,
            updatedBy: authorId,
        });
        if (!updated) {
            throw new AppError('Failed to update membership', STATUS_CODES.INTERNAL_SERVER_ERROR);
        }
        await MembershipCache.invalidate(id);
        return MembershipMapper.toDto(updated);
    }
    static async invalidate(id) {
        await MembershipCache.invalidate(id);
    }
    static async getMyActiveMemberships(userId) {
        const list = await MembershipRepository.findByUserId(userId);
        return list
            .filter((membership) => membership.status === MembershipStatus.ACTIVE)
            .map(MembershipMapper.toDto);
    }
    static async listPendingInvitations(userId) {
        const list = await MembershipRepository.findByUserId(userId);
        return list
            .filter((membership) => membership.status === MembershipStatus.PENDING)
            .map(MembershipMapper.toDto);
    }
    static async acceptInvitation(id, userId) {
        const membership = await MembershipRepository.findById(id);
        if (!membership || membership.userId !== userId)
            throw new AppError('Invitation not found', STATUS_CODES.NOT_FOUND);
        const updated = await MembershipRepository.update(id, { status: MembershipStatus.ACTIVE });
        await MembershipCache.invalidate(id);
        return updated ? MembershipMapper.toDto(updated) : null;
    }
    static async rejectInvitation(id, userId, _reason) {
        const membership = await MembershipRepository.findById(id);
        if (!membership || membership.userId !== userId)
            throw new AppError('Invitation not found', STATUS_CODES.NOT_FOUND);
        const updated = await MembershipRepository.update(id, { status: MembershipStatus.REJECTED });
        await MembershipCache.invalidate(id);
        return updated ? MembershipMapper.toDto(updated) : null;
    }
    static async list(options = {}) {
        const { data, nextCursor } = await MembershipRepository.findPaginated({
            ...options,
            status: options.status,
            limit: options.limit ? Number(options.limit) : 20,
        });
        return {
            data: data.map(MembershipMapper.toDto),
            nextCursor,
        };
    }
    static async activate(id) {
        const updated = await MembershipRepository.update(id, { status: MembershipStatus.ACTIVE });
        await MembershipCache.invalidate(id);
        return updated ? MembershipMapper.toDto(updated) : null;
    }
    static async reject(id, _reason) {
        const updated = await MembershipRepository.update(id, { status: MembershipStatus.REJECTED });
        await MembershipCache.invalidate(id);
        return updated ? MembershipMapper.toDto(updated) : null;
    }
    static async suspend(id, _reason) {
        const updated = await MembershipRepository.update(id, { status: MembershipStatus.SUSPENDED });
        await MembershipCache.invalidate(id);
        return updated ? MembershipMapper.toDto(updated) : null;
    }
    static async revoke(id, _reason) {
        const updated = await MembershipRepository.update(id, { status: MembershipStatus.REVOKED });
        await MembershipCache.invalidate(id);
        try {
            await PermissionService.removeMembership(id);
        }
        catch {
            // non-blocking
        }
        return updated ? MembershipMapper.toDto(updated) : null;
    }
    static async updateRole(id, roleId, _reason) {
        const updated = await MembershipRepository.update(id, { roleId });
        await MembershipCache.invalidate(id);
        return updated ? MembershipMapper.toDto(updated) : null;
    }
    static async listByCampus(campusId) {
        const list = await MembershipRepository.findByCampusId(campusId);
        return list.map(MembershipMapper.toDto);
    }
    static async listMini(organizationId) {
        const list = organizationId
            ? await MembershipRepository.findByOrganizationId(organizationId)
            : [];
        return list.map(MembershipMapper.toMiniDto);
    }
    static async getMiniById(idOrIds) {
        if (Array.isArray(idOrIds)) {
            if (!idOrIds.length)
                return {};
            const rows = await MembershipRepository.findByIds(idOrIds);
            const result = {};
            for (const row of rows) {
                result[row.id] = MembershipMapper.toMiniDto(row);
            }
            return result;
        }
        const membership = await MembershipRepository.findById(idOrIds);
        if (!membership)
            return null;
        return MembershipMapper.toMiniDto(membership);
    }
    static async deleteMembership(id, authorId, _reason) {
        const membership = await MembershipRepository.findById(id);
        if (!membership) {
            throw new AppError('Membership not found', STATUS_CODES.NOT_FOUND);
        }
        await MembershipRepository.softDelete(id, authorId);
        await MembershipCache.invalidate(id);
        try {
            await PermissionService.removeMembership(id);
        }
        catch {
            // non-blocking
        }
        return { success: true, message: 'Membership deleted successfully' };
    }
    static async delete(id, deletedBy) {
        await this.deleteMembership(id, deletedBy);
    }
}
