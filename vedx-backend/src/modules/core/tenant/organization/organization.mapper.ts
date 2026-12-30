import type { OrganizationRow } from './organization.types.js';
import type { OrganizationResponseDto, OrganizationMiniResponseDto } from './organization.dto.js';
import {
  OrganizationType,
  OrganizationDeliveryMode,
  OrganizationStatus,
} from './organization.constants.js';

export class OrganizationMapper {
  static toDto(organization: OrganizationRow): OrganizationResponseDto {
    return {
      id: organization.id,
      name: organization.name,
      code: organization.code,
      type: organization.type as OrganizationType,
      status: organization.status as OrganizationStatus,
      deliveryMode: organization.deliveryMode as OrganizationDeliveryMode,
      verified: organization.verified,
      tagline: organization.tagline,
      description: organization.description,
      logoId: organization.logoId,
      establishedAt: organization.establishedAt,
      createdAt: organization.createdAt.toISOString(),
    };
  }

  static toMiniDto(
    organization:
      | OrganizationRow
      | {
          id?: string;
          name?: string;
          code?: string;
          type?: OrganizationType;
          status?: OrganizationStatus;
        }
      | string
      | null
      | undefined,
  ): OrganizationMiniResponseDto {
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
      type: (organization.type as OrganizationType) || OrganizationType.OTHER,
      status: (organization.status as OrganizationStatus) || OrganizationStatus.ACTIVE,
    };
  }
}

export const toOrganizationMiniDTO = OrganizationMapper.toMiniDto;
export const toOrganizationDTO = OrganizationMapper.toDto;
