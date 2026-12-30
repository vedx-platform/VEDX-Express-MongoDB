import type { InferSelectModel, InferInsertModel } from 'drizzle-orm';
import type { organizations } from '../../../../db/schema/organization.schema.js';
import {
  OrganizationType,
  OrganizationDeliveryMode,
  OrganizationStatus,
} from './organization.constants.js';
import type {
  CreateOrganizationInputBody,
  UpdateOrganizationInputBody,
} from './organization.schema.js';

export { OrganizationType, OrganizationDeliveryMode, OrganizationStatus };

export type OrganizationRow = InferSelectModel<typeof organizations>;
export type OrganizationInsert = InferInsertModel<typeof organizations>;
export type OrganizationUpdate = Partial<Omit<OrganizationInsert, 'id' | 'createdAt'>>;

export type CreateOrganizationInput = CreateOrganizationInputBody & {
  createdBy: string;
};

export type UpdateOrganizationInput = UpdateOrganizationInputBody & {
  updatedBy?: string;
};
