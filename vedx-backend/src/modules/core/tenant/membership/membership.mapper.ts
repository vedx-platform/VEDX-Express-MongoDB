import type { MembershipRow } from './membership.types.js';
import type { MembershipResponseDto, MembershipMiniResponseDto } from './membership.dto.js';
import { MembershipStatus } from './membership.constants.js';

export class MembershipMapper {
  static toDto(membership: MembershipRow): MembershipResponseDto {
    return {
      id: membership.id,
      userId: membership.userId,
      organizationId: membership.organizationId,
      campusId: membership.campusId,
      roleId: membership.roleId,
      roleType: membership.roleType,
      status: membership.status as MembershipStatus,
      employmentType: membership.employmentType,
      joiningDate: membership.joiningDate,
      createdAt: membership.createdAt.toISOString(),
    };
  }

  static toMiniDto(
    membership:
      | MembershipRow
      | { id?: string; userId?: string; roleId?: string; status?: MembershipStatus | string }
      | string
      | null
      | undefined,
  ): MembershipMiniResponseDto {
    if (!membership) {
      return { id: '', userId: '', roleId: '', status: MembershipStatus.ACTIVE };
    }
    if (typeof membership === 'string') {
      return { id: membership, userId: '', roleId: '', status: MembershipStatus.ACTIVE };
    }
    const idVal = 'id' in membership && membership.id ? String(membership.id) : '';
    return {
      id: idVal,
      userId: membership.userId || '',
      roleId: membership.roleId || '',
      status: (membership.status as MembershipStatus) || MembershipStatus.ACTIVE,
    };
  }
}

export const toMembershipMiniDTO = MembershipMapper.toMiniDto;
export const toMembershipDTO = MembershipMapper.toDto;
