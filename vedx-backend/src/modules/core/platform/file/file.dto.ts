import { FileStatus, FileVisibility, OwnerScope, FilePurpose } from './file.constants.js';
import type { BaseListResponse } from '../../../../shared/types/base-list-response.js';

export interface FileResponseDto {
  id: string;
  originalName: string;
  extension: string;
  purpose: FilePurpose | string;
  ownerScope: OwnerScope | string;
  ownerUserId?: string | null;
  ownerOrganizationId?: string | null;
  status: FileStatus | string;
  visibility: FileVisibility | string;
  mimeType: string;
  sizeBytes: number;
  expiresAt?: string | null;
  metadata?: Record<string, unknown> | null;
  createdAt: string;
  updatedAt: string;
}

export interface UploadSessionResponseDto {
  sessionId: string;
  fileId: string;
  uploadType: 'SINGLE' | 'MULTIPART';
  uploadUrl: string;
  expiresInSeconds: number;
  headers: Record<string, string>;
}

export interface ConfirmUploadResponseDto {
  fileId: string;
  status: FileStatus | string;
  totalAccountedSizeBytes: number;
}

export interface FileUrlResponseDto {
  url: string;
  expiresInSeconds?: number;
  variant?: string;
}

export interface FileLinkResponseDto {
  linkId: string;
  fileId: string;
  resourceType: string;
  resourceId: string;
  purpose: string;
  sortOrder: number;
  createdAt: string;
}

export interface FileShareResponseDto {
  id: string;
  fileId: string;
  sharedByUserId: string;
  sharedWithUserId: string;
  permissionLevel: string;
  expiresAt?: string | null;
  createdAt: string;
}

export interface FileActionResultDto {
  success: boolean;
  message?: string;
}

export interface FileStatsResponseDto {
  count: number;
  totalSizeBytes: number;
}

export type FilePaginatedResponseDto = BaseListResponse<FileResponseDto>;
