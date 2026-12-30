export class SessionMapper {
    static toDto(session) {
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
            status: session.status,
            lastActivityAt: session.lastActivityAt.toISOString(),
            expiresAt: session.expiresAt.toISOString(),
            createdAt: session.createdAt.toISOString(),
        };
    }
    static toCachedDto(session, organizationPermissions) {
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
            status: session.status,
            permissions: session.permissions,
            organizationPermissions: organizationPermissions ||
                session.organizationPermissions ||
                {},
            lastActivityAt: new Date(session.lastActivityAt).getTime(),
            expiresAt: new Date(session.expiresAt).getTime(),
            createdAt: new Date(session.createdAt).getTime(),
        };
    }
}
