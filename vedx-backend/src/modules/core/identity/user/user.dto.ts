import type { UserStatus, Gender } from './user.constants.js';
import type { BaseListResponse } from '../../../../shared/types/base-list-response.js';
import type {
  ListUserQuery,
  ListUserMiniQuery,
  UpdateUserInputBody,
  UpdateUserPrivacyInputBody,
} from './user.schema.js';

export interface UserResponseDto {
  id: string;
  name: string;
  username: string;
  phone: string;
  email?: string | null;
  gender: Gender;
  dob: string;
  isVerified: boolean;
  status: UserStatus;
  isAdmin: boolean;
  createdAt: string;
}

export interface UserMiniDto {
  id: string;
  name: string;
  username: string;
  status: UserStatus;
  isVerified: boolean;
  avatarUrl: string | null;
}

export type UserMiniResponseDto = UserMiniDto;

export interface UserFullResponseDto extends UserResponseDto {
  bio?: string | null;
  skills: string[];
}

export type UpdateUserRequestDto = Partial<UpdateUserInputBody>;

export type UpdateUserPrivacyDto = UpdateUserPrivacyInputBody & {
  userId: string;
};

export type UserQueryDto = Partial<ListUserQuery>;

export type UserMiniQueryDto = ListUserMiniQuery;

export type UserPaginatedResponseDto = BaseListResponse<UserResponseDto>;

export interface UserActionResultDto {
  success: boolean;
  message?: string;
}

export interface BlockUserRequestDto {
  userId: string;
  reason: string;
}

export interface SuspendUserRequestDto {
  userId: string;
  reason: string;
  duration?: string;
}

export interface ChangeEmailRequestDto {
  userId: string;
  newEmail: string;
  challengeToken: string;
}

export interface ChangePhoneRequestDto {
  userId: string;
  newPhone: string;
  challengeToken: string;
}

export interface ChangeAadhaarRequestDto {
  userId: string;
  newAadhaar: string;
  challengeToken: string;
}
