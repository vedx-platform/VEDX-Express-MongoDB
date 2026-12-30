import { OrganizationType, OrganizationStatus, } from './organization.constants.js';
export class OrganizationMapper {
    static toDto(organization) {
        return {
            id: organization.id,
            name: organization.name,
            code: organization.code,
            type: organization.type,
            status: organization.status,
            deliveryMode: organization.deliveryMode,
            verified: organization.verified,
            tagline: organization.tagline,
            description: organization.description,
            logoId: organization.logoId,
            establishedAt: organization.establishedAt,
            createdAt: organization.createdAt.toISOString(),
        };
    }
    static toMiniDto(organization) {
        if (!organization) {
            return {
                id: '',
                name: '',
                code: '',
                type: OrganizationType.OTHER,
                status: OrganizationStatus.ACTIVE,
            };
        }
        if (typeof organization === 'string') {
            return {
                id: organization,
                name: '',
                code: '',
                type: OrganizationType.OTHER,
                status: OrganizationStatus.ACTIVE,
            };
        }
        const idVal = 'id' in organization && organization.id ? String(organization.id) : '';
        return {
            id: idVal,
            name: organization.name || '',
            code: organization.code || '',
            type: organization.type || OrganizationType.OTHER,
            status: organization.status || OrganizationStatus.ACTIVE,
        };
    }
}
export const toOrganizationMiniDTO = OrganizationMapper.toMiniDto;
export const toOrganizationDTO = OrganizationMapper.toDto;
