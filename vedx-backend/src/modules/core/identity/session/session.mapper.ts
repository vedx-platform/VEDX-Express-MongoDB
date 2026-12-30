import type { SessionRow } from './session.types.js';
import type { SessionResponseDto, CachedSessionDto } from './session.dto.js';
import type { SessionStatus } from './session.constants.js';

export class SessionMapper {
  static toDto(session: SessionRow): SessionResponseDto {
    return {
      id: session.id,
      userId: session.userId,
      isAdmin: session.isAdmin,
      membershipId: session.membershipId ?? null,
      roleId: session.roleId ?? null,
      organizationId: session.organizationId ?? null,
      campusId: session.campusId ?? null,
      deviceId: session.deviceId,
      deviceName: session.deviceName ?? null,
      ipAddress: session.ipAddress ?? null,
      status: session.status as SessionStatus,
      lastActivityAt: session.lastActivityAt.toISOString(),
      expiresAt: session.expiresAt.toISOString(),
      createdAt: session.createdAt.toISOString(),
    };
  }

  static toCachedDto(
    session: SessionRow,
    organizationPermissions?: Record<string, string>,
  ): CachedSessionDto {
    return {
      id: session.id,
      tokenHash: session.tokenHash,
      userId: session.userId,
      isAdmin: session.isAdmin,
      membershipId: session.membershipId ?? null,
      roleId: session.roleId ?? null,
      organizationId: session.organizationId ?? null,
      campusId: session.campusId ?? null,
      deviceId: session.deviceId,
      deviceName: session.deviceName ?? null,
      ipAddress: session.ipAddress ?? null,
      userAgent: session.userAgent ?? null,
      status: session.status as SessionStatus,
      permissions: session.permissions,
      organizationPermissions:
        organizationPermissions ||
        (session.organizationPermissions as Record<string, string>) ||
        {},
      lastActivityAt: new Date(session.lastActivityAt).getTime(),
      expiresAt: new Date(session.expiresAt).getTime(),
      createdAt: new Date(session.createdAt).getTime(),
    };
  }
}
