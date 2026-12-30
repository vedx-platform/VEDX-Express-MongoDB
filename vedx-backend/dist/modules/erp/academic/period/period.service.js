import { PeriodRepository } from './period.repository.js';
import { PeriodMapper } from './period.mapper.js';
import { PeriodCache } from './period.cache.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
export class PeriodService {
    static async list(options = {}) {
        const isCurrent = typeof options.isCurrent === 'string' ? options.isCurrent === 'true' : options.isCurrent;
        const { data, nextCursor } = await PeriodRepository.findPaginated({
            ...options,
            isCurrent,
            limit: options.limit ? Number(options.limit) : 20,
        });
        return {
            data: data.map(PeriodMapper.toDto),
            nextCursor,
        };
    }
    static async getById(id) {
        const cached = await PeriodCache.get(id);
        if (cached)
            return cached;
        const p = await PeriodRepository.findById(id);
        if (!p) {
            throw new AppError('Academic period not found', STATUS_CODES.NOT_FOUND);
        }
        const dto = PeriodMapper.toDto(p);
        await PeriodCache.set(id, dto);
        return dto;
    }
    static async getByOrganizationId(organizationId) {
        const list = await PeriodRepository.findByOrganizationId(organizationId);
        return list.map(PeriodMapper.toDto);
    }
    static async create(input) {
        const p = await PeriodRepository.create({
            organizationId: input.organizationId,
            campusId: input.campusId,
            name: input.name,
            code: input.code,
            startDate: input.startDate,
            endDate: input.endDate,
            isCurrent: input.isCurrent || false,
            createdBy: input.createdBy,
        });
        const dto = PeriodMapper.toDto(p);
        await PeriodCache.set(p.id, dto);
        return dto;
    }
    static async update(id, input) {
        const p = await PeriodRepository.findById(id);
        if (!p) {
            throw new AppError('Academic period not found', STATUS_CODES.NOT_FOUND);
        }
        const updated = await PeriodRepository.update(id, input);
        if (!updated) {
            throw new AppError('Failed to update academic period', STATUS_CODES.INTERNAL_SERVER_ERROR);
        }
        await PeriodCache.invalidate(id);
        return PeriodMapper.toDto(updated);
    }
    static async delete(id, deletedBy) {
        const p = await PeriodRepository.findById(id);
        if (!p) {
            throw new AppError('Academic period not found', STATUS_CODES.NOT_FOUND);
        }
        await PeriodRepository.softDelete(id, deletedBy);
        await PeriodCache.invalidate(id);
    }
}
