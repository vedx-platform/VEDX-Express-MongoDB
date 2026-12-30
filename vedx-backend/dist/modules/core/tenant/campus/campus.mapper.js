import { CampusStatus } from './campus.constants.js';
export class CampusMapper {
    static toDto(campus) {
        return {
            id: campus.id,
            organizationId: campus.organizationId,
            name: campus.name,
            code: campus.code,
            status: campus.status,
            isMainCampus: campus.isMainCampus,
            createdAt: campus.createdAt.toISOString(),
        };
    }
    static toMiniDto(campus) {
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
            status: campus.status || CampusStatus.ACTIVE,
        };
    }
}
export const toCampusMiniDTO = CampusMapper.toMiniDto;
export const toCampusDTO = CampusMapper.toDto;
