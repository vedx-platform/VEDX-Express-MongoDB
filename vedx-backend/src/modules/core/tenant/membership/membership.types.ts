import type { InferSelectModel, InferInsertModel } from 'drizzle-orm';
import type { memberships } from '../../../../db/schema/organization.schema.js';
import { MembershipStatus, MembershipRoleType, EmploymentType } from './membership.constants.js';
import type { CreateMembershipInputBody, UpdateMembershipInputBody } from './membership.schema.js';

export { MembershipStatus, MembershipRoleType, EmploymentType };

export type MembershipRow = InferSelectModel<typeof memberships>;
export type MembershipInsert = InferInsertModel<typeof memberships>;
export type MembershipUpdate = Partial<Omit<MembershipInsert, 'id' | 'createdAt'>>;

export type CreateMembershipInput = CreateMembershipInputBody & {
  status?: MembershipStatus;
  createdBy?: string;
};

export type UpdateMembershipInput = UpdateMembershipInputBody & {
  updatedBy?: string;
};
