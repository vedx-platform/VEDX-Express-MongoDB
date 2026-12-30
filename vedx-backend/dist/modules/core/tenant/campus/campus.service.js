import { CampusRepository } from './campus.repository.js';
import { CampusMapper } from './campus.mapper.js';
import { CampusCache } from './campus.cache.js';
import { CampusStatus } from './campus.constants.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
export class CampusService {
    static async getById(id) {
        const cached = await CampusCache.get(id);
        if (cached)
            return cached;
        const campus = await CampusRepository.findById(id);
        if (!campus) {
            throw new AppError('Campus not found', STATUS_CODES.NOT_FOUND);
        }
        const dto = CampusMapper.toDto(campus);
        await CampusCache.set(id, dto);
        return dto;
    }
    static async create(input) {
        const code = input.code ||
            `${input.name.toLowerCase().replace(/[^a-z0-9]/g, '')}${Math.floor(100 + Math.random() * 900)}`;
        const existing = await CampusRepository.findByOrgAndCode(input.organizationId, code);
        if (existing) {
            throw new AppError('Campus code already exists in this organization', STATUS_CODES.CONFLICT);
        }
        const campus = await CampusRepository.create({
            organizationId: input.organizationId,
            name: input.name,
            code,
            isMainCampus: input.isMainCampus || false,
            status: input.status || CampusStatus.ACTIVE,
            createdBy: input.createdBy,
        });
        const dto = CampusMapper.toDto(campus);
        await CampusCache.set(campus.id, dto);
        return dto;
    }
    static async update(id, updateBody, authorId) {
        const campus = await CampusRepository.findById(id);
        if (!campus) {
            throw new AppError('Campus not found', STATUS_CODES.NOT_FOUND);
        }
        const updated = await CampusRepository.update(id, {
            ...updateBody,
            updatedBy: authorId,
        });
        if (!updated) {
            throw new AppError('Failed to update campus', STATUS_CODES.INTERNAL_SERVER_ERROR);
        }
        await CampusCache.invalidate(id);
        return CampusMapper.toDto(updated);
    }
    static async deleteCampus(id, authorId) {
        const campus = await CampusRepository.findById(id);
        if (!campus) {
            throw new AppError('Campus not found', STATUS_CODES.NOT_FOUND);
        }
        await CampusRepository.softDelete(id, authorId);
        await CampusCache.invalidate(id);
        return { success: true, message: 'Campus deleted successfully' };
    }
    static async list(organizationId, query) {
        const { data, nextCursor } = await CampusRepository.findPaginated({
            organizationId: organizationId || query?.organizationId,
            status: query?.status,
            search: query?.search,
            limit: query?.limit,
            cursor: query?.cursor,
        });
        return {
            data: data.map(CampusMapper.toDto),
            nextCursor,
        };
    }
    static async listMini(organizationId) {
        const campuses = organizationId
            ? await CampusRepository.findByOrganizationId(organizationId)
            : [];
        return campuses.map(CampusMapper.toMiniDto);
    }
    static async getMiniById(idOrIds) {
        if (Array.isArray(idOrIds)) {
            const rows = await CampusRepository.findByIds(idOrIds);
            const result = {};
            for (const c of rows) {
                result[c.id] = CampusMapper.toMiniDto(c);
            }
            return result;
        }
        else {
            const c = await CampusRepository.findById(idOrIds);
            if (!c)
                return null;
            return CampusMapper.toMiniDto(c);
        }
    }
    static async getStatus(id) {
        const campus = await this.getById(id);
        return { id: campus.id, status: campus.status };
    }
    static async updateSchedule(id, _scheduleBody) {
        return this.getById(id);
    }
    static async setPrimaryCampus(id, authorId) {
        const updated = await CampusRepository.update(id, { isMainCampus: true, updatedBy: authorId });
        if (!updated)
            return null;
        await CampusCache.invalidate(id);
        return CampusMapper.toDto(updated);
    }
}
