import type { InferSelectModel, InferInsertModel } from 'drizzle-orm';
import type { campuses } from '../../../../db/schema/organization.schema.js';
import { CampusStatus } from './campus.constants.js';
import type { CreateCampusInputBody, UpdateCampusInputBody } from './campus.schema.js';

export { CampusStatus };

export type CampusRow = InferSelectModel<typeof campuses>;
export type CampusInsert = InferInsertModel<typeof campuses>;
export type CampusUpdate = Partial<Omit<CampusInsert, 'id' | 'createdAt'>>;

export type CreateCampusInput = CreateCampusInputBody & {
  organizationId: string;
  createdBy: string;
};

export type UpdateCampusInput = UpdateCampusInputBody & {
  updatedBy?: string;
};
