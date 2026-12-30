import type { InferSelectModel, InferInsertModel } from 'drizzle-orm';
import { academicPeriods } from '../../../../db/schema/erp.schema.js';
import type {
  CreateAcademicPeriodInputBody,
  UpdateAcademicPeriodInputBody,
} from './period.schema.js';

export type AcademicPeriodRow = InferSelectModel<typeof academicPeriods>;
export type AcademicPeriodInsert = InferInsertModel<typeof academicPeriods>;

export type CreateAcademicPeriodInput = CreateAcademicPeriodInputBody & {
  createdBy?: string;
};

export type UpdateAcademicPeriodInput = UpdateAcademicPeriodInputBody & {
  updatedBy?: string;
};
