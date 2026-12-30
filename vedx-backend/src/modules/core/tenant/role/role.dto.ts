import type { BaseListResponse } from '../../../../shared/types/base-list-response.js';

export interface RoleResponseDto {
  id: string;
  organizationId: string;
  campusId: string;
  name: string;
  code: string;
  description?: string | null;
  attendanceRequired: boolean;
  permissionsBitmask: string;
  createdAt: string;
}

export interface RoleMiniResponseDto {
  id: string;
  name: string;
  code: string;
  category?: string;
}

export interface RoleActionResultDto {
  success: boolean;
  message?: string;
}

export type RolePaginatedResponseDto = BaseListResponse<RoleResponseDto>;
