import type { CampusRow } from './campus.types.js';
import type { CampusResponseDto, CampusMiniResponseDto } from './campus.dto.js';
import { CampusStatus } from './campus.constants.js';

export class CampusMapper {
  static toDto(campus: CampusRow): CampusResponseDto {
    return {
      id: campus.id,
      organizationId: campus.organizationId,
      name: campus.name,
      code: campus.code,
      status: campus.status as CampusStatus,
      isMainCampus: campus.isMainCampus,
      createdAt: campus.createdAt.toISOString(),
    };
  }

  static toMiniDto(
    campus:
      | CampusRow
      | { id?: string; name?: string; code?: string; status?: CampusStatus }
      | string
      | null
      | undefined,
  ): CampusMiniResponseDto {
    if (!campus) {
      return { id: '', name: '', code: '', status: CampusStatus.ACTIVE };
    }
    if (typeof campus === 'string') {
      return { id: campus, name: '', code: '', status: CampusStatus.ACTIVE };
    }
    const idVal = 'id' in campus && campus.id ? String(campus.id) : '';
    return {
      id: idVal,
      name: campus.name || '',
      code: campus.code || '',
      status: (campus.status as CampusStatus) || CampusStatus.ACTIVE,
    };
  }
}

export const toCampusMiniDTO = CampusMapper.toMiniDto;
export const toCampusDTO = CampusMapper.toDto;
