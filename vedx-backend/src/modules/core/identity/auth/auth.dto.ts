import type { UserMiniDto } from '../user/user.dto.js';

export interface CompleteRegistrationResponseDto {
  userId: string;
  username: string;
}

export type VerifyRegistrationResponseDto = CompleteRegistrationResponseDto;

export interface GetLoginAccountsResponseDto {
  accounts: UserMiniDto[];
}

export type VerifyLoginOtpResponseDto = GetLoginAccountsResponseDto;

export interface LoginResponseDto {
  token: string;
  user: UserMiniDto;
  membershipId?: string | null;
  organizationId?: string | null;
  campusId?: string | null;
  roleId?: string | null;
  permissions?: string;
  timestamp: string;
}

export interface SwitchMembershipResponseDto {
  membershipId: string;
  organizationId: string;
  campusId: string;
  roleId: string;
  timestamp: string;
}

export interface AuthActionResultDto {
  success: boolean;
  message?: string;
}
