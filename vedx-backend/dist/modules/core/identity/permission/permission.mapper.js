export class PermissionMapper {
    static toCheckDto(result, requiredBitmask) {
        return {
            hasAccess: result.hasAccess,
            userBitmask: result.bitmask,
            requiredBitmask,
        };
    }
    static toUserPermissions(row) {
        return {
            id: row.id,
            userId: row.userId,
            global: row.global,
            organizationPermissions: row.organizationPermissions ?? {},
            memberships: row.memberships ?? [],
            createdAt: row.createdAt,
            updatedAt: row.updatedAt,
        };
    }
}
export default PermissionMapper;
