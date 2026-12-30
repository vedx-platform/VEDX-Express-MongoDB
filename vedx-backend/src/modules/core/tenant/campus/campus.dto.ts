import type { CampusStatus } from './campus.constants.js';
import type { BaseListResponse } from '../../../../shared/types/base-list-response.js';

export interface CampusResponseDto {
  id: string;
  organizationId: string;
  name: string;
  code: string;
  status: CampusStatus;
  isMainCampus: boolean;
  createdAt: string;
}

export interface CampusMiniResponseDto {
  id: string;
  name: string;
  code: string;
  status: CampusStatus;
}

export interface CampusStatusResponseDto {
  id: string;
  status: CampusStatus;
}

export interface CampusActionResultDto {
  success: boolean;
  message?: string;
}

export type CampusPaginatedResponseDto = BaseListResponse<CampusResponseDto>;
