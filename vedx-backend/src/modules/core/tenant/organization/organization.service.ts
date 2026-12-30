import { OrganizationRepository } from './organization.repository.js';
import { OrganizationMapper } from './organization.mapper.js';
import { OrganizationCache } from './organization.cache.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import { OrganizationStatus, OrganizationDeliveryMode } from './organization.constants.js';
import type { CreateOrganizationInput, UpdateOrganizationInput } from './organization.types.js';
import type {
  OrganizationResponseDto,
  OrganizationMiniResponseDto,
  OrganizationQueryDto,
  OrganizationMiniQueryDto,
  OrganizationPaginatedResponseDto,
  OrganizationActionResultDto,
} from './organization.dto.js';

export class OrganizationService {
  static async getById(id: string): Promise<OrganizationResponseDto> {
    const cached = await OrganizationCache.get(id);
    if (cached) return cached;

    const organization = await OrganizationRepository.findById(id);
    if (!organization) {
      throw new AppError('Organization not found', STATUS_CODES.NOT_FOUND);
    }

    const dto = OrganizationMapper.toDto(organization);
    await OrganizationCache.set(id, dto);
    return dto;
  }

  static async create(input: CreateOrganizationInput): Promise<OrganizationResponseDto> {
    const code =
      input.code ||
      `${input.name.toLowerCase().replace(/[^a-z0-9]/g, '')}${Math.floor(100 + Math.random() * 900)}`;

    const existing = await OrganizationRepository.findByCode(code);
    if (existing) {
      throw new AppError('Organization code is already taken', STATUS_CODES.CONFLICT);
    }

    const organization = await OrganizationRepository.create({
      name: input.name,
      code,
      type: input.type,
      deliveryMode: input.deliveryMode || OrganizationDeliveryMode.ONSITE,
      tagline: input.tagline,
      description: input.description,
      logoId: input.logoId || null,
      establishedAt:
        input.establishedAt instanceof Date
          ? input.establishedAt.toISOString().split('T')[0]
          : input.establishedAt || null,
      status: OrganizationStatus.PENDING,
      createdBy: input.createdBy,
    });

    const dto = OrganizationMapper.toDto(organization);
    await OrganizationCache.set(organization.id, dto);
    return dto;
  }

  static async update(
    id: string,
    input: UpdateOrganizationInput,
    authorId?: string,
  ): Promise<OrganizationResponseDto> {
    const organization = await OrganizationRepository.findById(id);
    if (!organization) {
      throw new AppError('Organization not found', STATUS_CODES.NOT_FOUND);
    }

    if (input.code && input.code !== organization.code) {
      const existing = await OrganizationRepository.findByCode(input.code);
      if (existing && existing.id !== id) {
        throw new AppError('Organization code is already taken', STATUS_CODES.CONFLICT);
      }
    }

    const updateData: any = {
      ...input,
      updatedBy: authorId,
    };
    if (input.establishedAt instanceof Date) {
      updateData.establishedAt = input.establishedAt.toISOString().split('T')[0];
    }
    const updated = await OrganizationRepository.update(id, updateData);
    if (!updated) {
      throw new AppError('Failed to update organization', STATUS_CODES.INTERNAL_SERVER_ERROR);
    }

    await OrganizationCache.invalidate(id);
    return OrganizationMapper.toDto(updated);
  }

  static async delete(id: string, authorId?: string): Promise<OrganizationActionResultDto> {
    const organization = await OrganizationRepository.findById(id);
    if (!organization) {
      throw new AppError('Organization not found', STATUS_CODES.NOT_FOUND);
    }

    await OrganizationRepository.softDelete(id, authorId);
    await OrganizationCache.invalidate(id);
    return { success: true, message: 'Organization deleted successfully' };
  }

  static async deleteOrganization(
    id: string,
    authorId?: string,
  ): Promise<OrganizationActionResultDto> {
    return this.delete(id, authorId);
  }

  static async list(query?: OrganizationQueryDto): Promise<OrganizationPaginatedResponseDto> {
    const { data, nextCursor } = await OrganizationRepository.findPaginated({
      cursor: query?.cursor,
      limit: query?.limit,
      status: query?.status,
      type: query?.type,
      deliveryMode: query?.deliveryMode,
      verified: query?.verified,
      search: query?.search,
    });
    return {
      data: data.map(OrganizationMapper.toDto),
      nextCursor,
    };
  }

  static async listMini(query?: OrganizationMiniQueryDto): Promise<OrganizationMiniResponseDto[]> {
    const ids = query?.ids ? query.ids.split(',').filter(Boolean) : undefined;
    const rows = await OrganizationRepository.findMini({
      ids,
      search: query?.search,
      limit: query?.limit,
    });
    return rows.map(OrganizationMapper.toMiniDto);
  }

  static async getMiniById(
    idOrIds: string | string[],
  ): Promise<OrganizationMiniResponseDto | Record<string, OrganizationMiniResponseDto> | null> {
    if (Array.isArray(idOrIds)) {
      const rows = await OrganizationRepository.findByIds(idOrIds);
      const result: Record<string, OrganizationMiniResponseDto> = {};
      for (const organization of rows) {
        result[organization.id] = OrganizationMapper.toMiniDto(organization);
      }
      return result;
    } else {
      const organization = await OrganizationRepository.findById(idOrIds);
      if (!organization) return null;
      return OrganizationMapper.toMiniDto(organization);
    }
  }

  static async verify(
    id: string,
    verified: boolean,
    authorId?: string,
  ): Promise<OrganizationResponseDto> {
    const organization = await OrganizationRepository.findById(id);
    if (!organization) {
      throw new AppError('Organization not found', STATUS_CODES.NOT_FOUND);
    }

    const status = verified ? OrganizationStatus.ACTIVE : OrganizationStatus.BLOCKED;
    const updated = await OrganizationRepository.update(id, {
      status,
      verified,
      updatedBy: authorId,
    });
    if (!updated) {
      throw new AppError(
        'Failed to update organization verification',
        STATUS_CODES.INTERNAL_SERVER_ERROR,
      );
    }

    await OrganizationCache.invalidate(id);
    return OrganizationMapper.toDto(updated);
  }

  static async suspend(id: string, authorId?: string): Promise<OrganizationResponseDto> {
    const organization = await OrganizationRepository.findById(id);
    if (!organization) {
      throw new AppError('Organization not found', STATUS_CODES.NOT_FOUND);
    }

    const updated = await OrganizationRepository.update(id, {
      status: OrganizationStatus.SUSPENDED,
      updatedBy: authorId,
    });
    if (!updated) {
      throw new AppError('Failed to suspend organization', STATUS_CODES.INTERNAL_SERVER_ERROR);
    }

    await OrganizationCache.invalidate(id);
    return OrganizationMapper.toDto(updated);
  }

  static async activate(id: string, authorId?: string): Promise<OrganizationResponseDto> {
    const organization = await OrganizationRepository.findById(id);
    if (!organization) {
      throw new AppError('Organization not found', STATUS_CODES.NOT_FOUND);
    }

    const updated = await OrganizationRepository.update(id, {
      status: OrganizationStatus.ACTIVE,
      updatedBy: authorId,
    });
    if (!updated) {
      throw new AppError('Failed to activate organization', STATUS_CODES.INTERNAL_SERVER_ERROR);
    }

    await OrganizationCache.invalidate(id);
    return OrganizationMapper.toDto(updated);
  }
}
