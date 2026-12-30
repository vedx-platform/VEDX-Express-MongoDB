import {
  pgTable,
  uuid,
  varchar,
  boolean,
  timestamp,
  text,
  jsonb,
  index,
  uniqueIndex,
  type AnyPgColumn,
} from 'drizzle-orm/pg-core';
import { sql } from 'drizzle-orm';
import { users } from './user.schema.js';
import { organizations, campuses } from './organization.schema.js';

// ╔══════════════════════════════════════════════╗
// ║              ROLES TABLE                     ║
// ╚══════════════════════════════════════════════╝
export const roles = pgTable(
  'roles',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    organizationId: uuid('organization_id')
      .notNull()
      .references((): AnyPgColumn => organizations.id, { onDelete: 'cascade' }),
    campusId: uuid('campus_id')
      .notNull()
      .references((): AnyPgColumn => campuses.id, { onDelete: 'cascade' }),
    name: varchar('name', { length: 50 }).notNull(),
    code: varchar('code', { length: 50 }).notNull(),
    description: varchar('description', { length: 200 }),
    attendanceRequired: boolean('attendance_required').notNull().default(false),
    permissionsBitmask: varchar('permissions_bitmask', { length: 255 }).notNull().default('0'),
    createdBy: uuid('created_by').references((): AnyPgColumn => users.id),
    updatedBy: uuid('updated_by').references((): AnyPgColumn => users.id),
    deletedAt: timestamp('deleted_at', { withTimezone: true }),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    uniqueIndex('uniq_roles_campus_code_active')
      .on(table.campusId, table.code)
      .where(sql`deleted_at IS NULL`),
    index('idx_roles_organization').on(table.organizationId),
    index('idx_roles_campus').on(table.campusId),
    index('idx_roles_created_by').on(table.createdBy),
  ],
);

// ╔══════════════════════════════════════════════╗
// ║           PERMISSIONS TABLE                  ║
// ╚══════════════════════════════════════════════╝
export const permissions = pgTable('permissions', {
  id: uuid('id').primaryKey().defaultRandom(),
  userId: uuid('user_id')
    .notNull()
    .unique()
    .references((): AnyPgColumn => users.id, { onDelete: 'cascade' }),
  global: text('global').notNull().default('0'),
  organizationPermissions: jsonb('organization_permissions')
    .$type<Record<string, string>>()
    .notNull()
    .default({}),
  memberships: jsonb('memberships')
    .$type<
      Array<{
        membershipId: string;
        organizationId: string;
        campusId: string;
        roleId: string;
        permissions: string;
        computed: string;
      }>
    >()
    .notNull()
    .default([]),
  createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
  updatedAt: timestamp('updated_at', { withTimezone: true }).notNull().defaultNow(),
});

export type PermissionRow = typeof permissions.$inferSelect;
export type PermissionInsert = typeof permissions.$inferInsert;
