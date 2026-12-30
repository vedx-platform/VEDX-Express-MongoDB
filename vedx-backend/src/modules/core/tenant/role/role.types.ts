import type { InferSelectModel, InferInsertModel } from 'drizzle-orm';
import type { roles } from '../../../../db/schema/role.schema.js';
import { Role } from './role.constants.js';
import type { CreateRoleInputBody, UpdateRoleInputBody } from './role.schema.js';

export { Role };

export type RoleRow = InferSelectModel<typeof roles>;
export type RoleInsert = InferInsertModel<typeof roles>;
export type RoleUpdate = Partial<Omit<RoleInsert, 'id' | 'createdAt'>>;

export type CreateRoleInput = CreateRoleInputBody & {
  createdBy?: string;
};

export type UpdateRoleInput = UpdateRoleInputBody & {
  updatedBy?: string;
};
