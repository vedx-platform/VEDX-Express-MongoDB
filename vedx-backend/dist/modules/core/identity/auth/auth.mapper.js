export class AuthMapper {
    static toLoginResponseDto(data) {
        return {
            token: data.token,
            user: data.user,
            membershipId: data.membershipId,
            organizationId: data.organizationId,
            campusId: data.campusId,
            roleId: data.roleId,
            permissions: data.permissions,
            timestamp: new Date().toISOString(),
        };
    }
    static toSwitchMembershipResponseDto(data) {
        return {
            membershipId: data.membershipId,
            organizationId: data.organizationId,
            campusId: data.campusId,
            roleId: data.roleId,
            timestamp: new Date().toISOString(),
        };
    }
}
