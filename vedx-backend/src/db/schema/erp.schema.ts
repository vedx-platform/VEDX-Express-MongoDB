import {
  pgTable,
  uuid,
  varchar,
  boolean,
  date,
  timestamp,
  index,
  uniqueIndex,
  check,
} from 'drizzle-orm/pg-core';
import { sql } from 'drizzle-orm';
import { organizations, campuses } from './organization.schema.js';
import { users } from './user.schema.js';

export const academicPeriods = pgTable(
  'erp_academic_periods',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    organizationId: uuid('organization_id')
      .notNull()
      .references(() => organizations.id, { onDelete: 'cascade' }),
    campusId: uuid('campus_id').references(() => campuses.id, { onDelete: 'cascade' }),
    name: varchar('name', { length: 100 }).notNull(),
    code: varchar('code', { length: 20 }).notNull(),
    startDate: date('start_date', { mode: 'string' }).notNull(),
    endDate: date('end_date', { mode: 'string' }).notNull(),
    isCurrent: boolean('is_current').default(false).notNull(),
    createdBy: uuid('created_by').references(() => users.id),
    updatedBy: uuid('updated_by').references(() => users.id),
    deletedAt: timestamp('deleted_at', { withTimezone: true }),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    uniqueIndex('uniq_academic_periods_code_active')
      .on(table.organizationId, table.code)
      .where(sql`deleted_at IS NULL`),
    uniqueIndex('uniq_academic_periods_current_campus')
      .on(table.campusId)
      .where(sql`is_current = TRUE AND deleted_at IS NULL AND campus_id IS NOT NULL`),
    uniqueIndex('uniq_academic_periods_current_org')
      .on(table.organizationId)
      .where(sql`is_current = TRUE AND deleted_at IS NULL AND campus_id IS NULL`),
    index('idx_academic_periods_organization').on(table.organizationId),
    index('idx_academic_periods_campus_current')
      .on(table.campusId, table.isCurrent)
      .where(sql`deleted_at IS NULL`),
    index('idx_academic_periods_created_by').on(table.createdBy),
    index('idx_academic_periods_updated_by').on(table.updatedBy),
    check('chk_academic_period_dates', sql`"end_date" >= "start_date"`),
  ],
);
