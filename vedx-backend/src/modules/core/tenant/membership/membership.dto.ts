import type {
  MembershipStatus,
  MembershipRoleType,
  EmploymentType,
} from './membership.constants.js';
import type { BaseListResponse } from '../../../../shared/types/base-list-response.js';

export interface MembershipResponseDto {
  id: string;
  userId: string;
  organizationId: string;
  campusId: string;
  roleId: string;
  roleType: MembershipRoleType | string;
  status: MembershipStatus | string;
  employmentType?: EmploymentType | string | null;
  joiningDate?: string | null;
  createdAt: string;
}

export interface MembershipMiniResponseDto {
  id: string;
  userId: string;
  roleId: string;
  status: MembershipStatus | string;
}

export interface MembershipActionResultDto {
  success: boolean;
  message?: string;
}

export type MembershipPaginatedResponseDto = BaseListResponse<MembershipResponseDto>;
