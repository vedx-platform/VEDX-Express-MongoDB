import type { SessionStatus } from './session.constants.js';
import type { BaseListResponse } from '../../../../shared/types/base-list-response.js';
import type { CreateSessionInputBody } from './session.schema.js';

export interface SessionResponseDto {
  id: string;
  userId: string;
  isAdmin: boolean;
  membershipId?: string | null;
  roleId?: string | null;
  organizationId?: string | null;
  campusId?: string | null;
  deviceId: string;
  deviceName?: string | null;
  ipAddress?: string | null;
  status: SessionStatus;
  lastActivityAt: string;
  expiresAt: string;
  createdAt: string;
}

export interface ActiveSessionListResponseDto {
  sessions: SessionResponseDto[];
  count: number;
}

export type CreateSessionDto = CreateSessionInputBody;

export type SessionPaginatedResponseDto = BaseListResponse<SessionResponseDto>;

export interface StatefulSessionInputDto {
  userId: string;
  isAdmin?: boolean;
  membershipId?: string | null;
  roleId?: string | null;
  organizationId?: string | null;
  campusId?: string | null;
  deviceId?: string;
  deviceName?: string;
  ipAddress?: string;
  userAgent?: string;
  permissions?: string;
  organizationPermissions?: Record<string, string>;
}

export interface StatefulSessionResponseDto {
  sessionDoc: CachedSessionDto;
  token: string;
}

export interface SessionActionResultDto {
  success: boolean;
}

export interface CachedSessionDto {
  id: string;
  tokenHash: string;
  userId: string;
  isAdmin: boolean;
  membershipId: string | null;
  roleId: string | null;
  organizationId: string | null;
  campusId: string | null;
  deviceId: string;
  deviceName?: string | null;
  ipAddress?: string | null;
  userAgent?: string | null;
  status: SessionStatus;
  permissions: string;
  organizationPermissions: Record<string, string>;
  lastActivityAt: number; // Unix epoch ms
  expiresAt: number; // Unix epoch ms
  createdAt: number; // Unix epoch ms
}
