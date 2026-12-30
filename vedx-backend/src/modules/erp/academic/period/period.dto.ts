import type { BaseListResponse } from '../../../../shared/types/base-list-response.js';

export interface AcademicPeriodResponseDto {
  id: string;
  organizationId: string;
  campusId?: string | null;
  name: string;
  code: string;
  startDate: string;
  endDate: string;
  isCurrent: boolean;
  createdAt: string;
}

export type AcademicPeriodPaginatedResponseDto = BaseListResponse<AcademicPeriodResponseDto>;
