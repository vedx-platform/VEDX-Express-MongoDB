export class RoleMapper {
    static toDto(role) {
        return {
            id: role.id,
            organizationId: role.organizationId,
            campusId: role.campusId,
            name: role.name,
            code: role.code,
            description: role.description,
            attendanceRequired: role.attendanceRequired,
            permissionsBitmask: role.permissionsBitmask,
            createdAt: role.createdAt.toISOString(),
        };
    }
    static toMiniDto(role) {
        if (!role) {
            return { id: '', name: '', code: '' };
        }
        if (typeof role === 'string') {
            return { id: role, name: '', code: '' };
        }
        const idVal = 'id' in role && role.id ? String(role.id) : '';
        return {
            id: idVal,
            name: role.name || '',
            code: role.code || '',
            category: 'category' in role ? role.category : undefined,
        };
    }
}
export const toRoleMiniDTO = RoleMapper.toMiniDto;
export const toRoleDTO = RoleMapper.toDto;
