import type { LoginResponseDto, SwitchMembershipResponseDto } from './auth.dto.js';
import type { UserMiniDto } from '../user/user.dto.js';

export class AuthMapper {
  static toLoginResponseDto(data: {
    user: UserMiniDto;
    token: string;
    membershipId?: string | null;
    organizationId?: string | null;
    campusId?: string | null;
    roleId?: string | null;
    permissions?: string;
  }): LoginResponseDto {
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

  static toSwitchMembershipResponseDto(data: {
    membershipId: string;
    organizationId: string;
    campusId: string;
    roleId: string;
  }): SwitchMembershipResponseDto {
    return {
      membershipId: data.membershipId,
      organizationId: data.organizationId,
      campusId: data.campusId,
      roleId: data.roleId,
      timestamp: new Date().toISOString(),
    };
  }
}
