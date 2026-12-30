import {
  pgTable,
  uuid,
  varchar,
  boolean,
  date,
  timestamp,
  index,
  uniqueIndex,
  type AnyPgColumn,
} from 'drizzle-orm/pg-core';
import { sql } from 'drizzle-orm';
import {
  organizationStatusEnum,
  organizationTypeEnum,
  deliveryModeEnum,
  campusStatusEnum,
  membershipStatusEnum,
  membershipRoleEnum,
  employmentTypeEnum,
} from './enums.schema.js';
import {
  OrganizationStatus,
  DeliveryMode,
} from '../../modules/core/tenant/organization/organization.enums.js';
import { CampusStatus } from '../../modules/core/tenant/campus/campus.enums.js';
import {
  MembershipStatus,
  MembershipRole,
} from '../../modules/core/tenant/membership/membership.enums.js';
import { users } from './user.schema.js';
import { files } from './file.schema.js';
import { roles } from './role.schema.js';

// ╔══════════════════════════════════════════════╗
// ║          ORGANIZATIONS TABLE                 ║
// ╚══════════════════════════════════════════════╝
export const organizations = pgTable(
  'organizations',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    name: varchar('name', { length: 100 }).notNull(),
    code: varchar('code', { length: 20 }).notNull(),
    status: organizationStatusEnum('status').notNull().default(OrganizationStatus.PENDING),
    type: organizationTypeEnum('type').notNull(),
    deliveryMode: deliveryModeEnum('delivery_mode').notNull().default(DeliveryMode.ONSITE),
    verified: boolean('verified').notNull().default(false),
    tagline: varchar('tagline', { length: 100 }),
    logoId: uuid('logo_id').references((): AnyPgColumn => files.id, { onDelete: 'set null' }),
    establishedAt: date('established_at', { mode: 'string' }),
    description: varchar('description', { length: 2000 }),
    createdBy: uuid('created_by')
      .notNull()
      .references((): AnyPgColumn => users.id),
    updatedBy: uuid('updated_by').references((): AnyPgColumn => users.id),
    deletedAt: timestamp('deleted_at', { withTimezone: true }),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    uniqueIndex('uniq_organizations_code_active')
      .on(table.code)
      .where(sql`deleted_at IS NULL`),
    index('idx_organization_status_created').on(table.status, table.createdAt, table.id),
    index('idx_organization_type_status').on(table.type, table.status, table.id),
    index('idx_organizations_logo_id').on(table.logoId),
    index('idx_organizations_created_by').on(table.createdBy),
  ],
);

// ╔══════════════════════════════════════════════╗
// ║            CAMPUSES TABLE                    ║
// ╚══════════════════════════════════════════════╝
export const campuses = pgTable(
  'campuses',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    organizationId: uuid('organization_id')
      .notNull()
      .references(() => organizations.id, { onDelete: 'cascade' }),
    name: varchar('name', { length: 100 }).notNull(),
    code: varchar('code', { length: 20 }).notNull(),
    status: campusStatusEnum('status').notNull().default(CampusStatus.ACTIVE),
    isMainCampus: boolean('is_main_campus').notNull().default(false),
    createdBy: uuid('created_by')
      .notNull()
      .references((): AnyPgColumn => users.id),
    updatedBy: uuid('updated_by').references((): AnyPgColumn => users.id),
    deletedAt: timestamp('deleted_at', { withTimezone: true }),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    uniqueIndex('uniq_campus_organization_code_active')
      .on(table.organizationId, table.code)
      .where(sql`deleted_at IS NULL`),
    uniqueIndex('uniq_campus_main_per_org')
      .on(table.organizationId)
      .where(sql`is_main_campus = TRUE AND deleted_at IS NULL`),
    index('idx_campus_organization_status').on(table.organizationId, table.status),
    index('idx_campuses_created_by').on(table.createdBy),
  ],
);

// ╔══════════════════════════════════════════════╗
// ║           MEMBERSHIPS TABLE                  ║
// ╚══════════════════════════════════════════════╝
export const memberships = pgTable(
  'memberships',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    userId: uuid('user_id')
      .notNull()
      .references((): AnyPgColumn => users.id, { onDelete: 'cascade' }),
    organizationId: uuid('organization_id')
      .notNull()
      .references(() => organizations.id, { onDelete: 'cascade' }),
    campusId: uuid('campus_id')
      .notNull()
      .references(() => campuses.id, { onDelete: 'cascade' }),
    roleId: uuid('role_id')
      .notNull()
      .references((): AnyPgColumn => roles.id, { onDelete: 'restrict' }),
    roleType: membershipRoleEnum('role_type').notNull().default(MembershipRole.STUDENT),
    status: membershipStatusEnum('status').notNull().default(MembershipStatus.ACTIVE),
    employmentType: employmentTypeEnum('employment_type'),
    joiningDate: date('joining_date', { mode: 'string' }),
    createdBy: uuid('created_by').references((): AnyPgColumn => users.id),
    updatedBy: uuid('updated_by').references((): AnyPgColumn => users.id),
    deletedAt: timestamp('deleted_at', { withTimezone: true }),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    uniqueIndex('uniq_membership_active')
      .on(table.userId, table.organizationId, table.campusId)
      .where(sql`deleted_at IS NULL`),
    index('idx_memberships_user').on(table.userId, table.status),
    index('idx_memberships_organization').on(table.organizationId, table.status),
    index('idx_memberships_campus_status')
      .on(table.campusId, table.status)
      .where(sql`deleted_at IS NULL`),
    index('idx_memberships_role_id').on(table.roleId),
    index('idx_memberships_created_by').on(table.createdBy),
  ],
);
