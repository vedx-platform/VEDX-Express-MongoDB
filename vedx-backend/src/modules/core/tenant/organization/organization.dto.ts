import type {
  OrganizationType,
  OrganizationDeliveryMode,
  OrganizationStatus,
} from './organization.constants.js';
import type { BaseListResponse } from '../../../../shared/types/base-list-response.js';
import type {
  ListOrganizationsQuery,
  ListMiniOrganizationsQuery,
  VerifyOrganizationInputBody,
} from './organization.schema.js';

export interface OrganizationResponseDto {
  id: string;
  name: string;
  code: string;
  type: OrganizationType;
  status: OrganizationStatus;
  deliveryMode: OrganizationDeliveryMode;
  verified: boolean;
  tagline?: string | null;
  description?: string | null;
  logoId?: string | null;
  establishedAt?: string | null;
  createdAt: string;
}

export interface OrganizationMiniResponseDto {
  id: string;
  name: string;
  code: string;
  type: OrganizationType;
  status: OrganizationStatus;
}

export type VerifyOrganizationRequestDto = VerifyOrganizationInputBody;

export type OrganizationQueryDto = Partial<ListOrganizationsQuery>;

export type OrganizationMiniQueryDto = ListMiniOrganizationsQuery;

export type OrganizationPaginatedResponseDto = BaseListResponse<OrganizationResponseDto>;

export interface OrganizationActionResultDto {
  success: boolean;
  message?: string;
}
