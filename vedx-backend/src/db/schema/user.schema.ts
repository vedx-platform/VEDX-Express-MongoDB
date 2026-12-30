import {
  pgTable,
  uuid,
  varchar,
  boolean,
  date,
  timestamp,
  text,
  numeric,
  index,
  unique,
  uniqueIndex,
  check,
  type AnyPgColumn,
} from 'drizzle-orm/pg-core';
import { sql } from 'drizzle-orm';
import {
  userStatusEnum,
  genderEnum,
  maritalStatusEnum,
  nationalityEnum,
  bloodGroupEnum,
  addressTypeEnum,
  educationLevelEnum,
  scoreTypeEnum,
} from './enums.schema.js';
import { UserStatus, Nationality, ScoreType } from '../../modules/core/identity/user/user.enums.js';
import { files } from './file.schema.js';

// ╔══════════════════════════════════════════════╗
// ║              USERS TABLE                     ║
// ╚══════════════════════════════════════════════╝
export const users = pgTable(
  'users',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    name: varchar('name', { length: 100 }).notNull(),
    username: varchar('username', { length: 30 }).notNull(),
    aadhaarHash: varchar('aadhaar_hash', { length: 128 }).notNull(),
    email: varchar('email', { length: 100 }),
    phone: varchar('phone', { length: 20 }).notNull(),
    avatarId: uuid('avatar_id').references((): AnyPgColumn => files.id, { onDelete: 'set null' }),
    passwordHash: varchar('password_hash', { length: 255 }).notNull(),
    gender: genderEnum('gender').notNull(),
    dob: date('dob', { mode: 'string' }).notNull(),
    isPrivate: boolean('is_private').notNull().default(false),
    isVerified: boolean('is_verified').notNull().default(false),
    status: userStatusEnum('status').notNull().default(UserStatus.ACTIVE),
    statusReason: varchar('status_reason', { length: 500 }),
    suspendedUntil: timestamp('suspended_until', { withTimezone: true }),
    isAdmin: boolean('is_admin').notNull().default(false),
    deletedAt: timestamp('deleted_at', { withTimezone: true }),
    createdBy: uuid('created_by').references((): AnyPgColumn => users.id, { onDelete: 'set null' }),
    updatedBy: uuid('updated_by').references((): AnyPgColumn => users.id, { onDelete: 'set null' }),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    uniqueIndex('uniq_users_username_active')
      .on(table.username)
      .where(sql`deleted_at IS NULL`),
    uniqueIndex('uniq_users_aadhaar_hash_active')
      .on(table.aadhaarHash)
      .where(sql`deleted_at IS NULL`),
    uniqueIndex('uniq_users_phone_active')
      .on(table.phone)
      .where(sql`deleted_at IS NULL`),
    uniqueIndex('uniq_users_email_active')
      .on(table.email)
      .where(sql`deleted_at IS NULL AND email IS NOT NULL`),
    index('idx_users_status_deleted').on(table.status, table.deletedAt),
    index('idx_users_admin_active')
      .on(table.isAdmin)
      .where(sql`is_admin = TRUE AND deleted_at IS NULL`),
    index('idx_users_status_created').on(table.status, table.createdAt, table.id),
    index('idx_users_avatar_id').on(table.avatarId),
    check('chk_users_phone_min_len', sql`length("phone") >= 10`),
  ],
);

// ╔══════════════════════════════════════════════╗
// ║           USER PROFILES TABLE                ║
// ╚══════════════════════════════════════════════╝
export const userProfiles = pgTable(
  'user_profiles',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    userId: uuid('user_id')
      .notNull()
      .unique()
      .references(() => users.id, { onDelete: 'cascade' }),
    bio: varchar('bio', { length: 200 }).default(''),
    maritalStatus: maritalStatusEnum('marital_status'),
    nationality: nationalityEnum('nationality').default(Nationality.INDIAN),
    religion: varchar('religion', { length: 50 }),
    casteCategory: varchar('caste_category', { length: 20 }),
    bloodGroup: bloodGroupEnum('blood_group'),
    disability: boolean('disability').default(false),
    languages: text('languages')
      .array()
      .default(sql`'{}'::text[]`),
    heightCm: numeric('height_cm', { precision: 5, scale: 1 }),
    weightKg: numeric('weight_kg', { precision: 5, scale: 1 }),
    allergies: text('allergies')
      .array()
      .default(sql`'{}'::text[]`),

    fatherName: varchar('father_name', { length: 100 }),
    fatherPhone: varchar('father_phone', { length: 20 }),
    fatherRelation: varchar('father_relation', { length: 30 }),
    fatherQualification: varchar('father_qualification', { length: 50 }),
    fatherOccupation: varchar('father_occupation', { length: 50 }),
    fatherIncome: varchar('father_income', { length: 50 }),

    motherName: varchar('mother_name', { length: 100 }),
    motherPhone: varchar('mother_phone', { length: 20 }),
    motherRelation: varchar('mother_relation', { length: 30 }),
    motherQualification: varchar('mother_qualification', { length: 50 }),
    motherOccupation: varchar('mother_occupation', { length: 50 }),
    motherIncome: varchar('mother_income', { length: 50 }),

    emergencyName: varchar('emergency_name', { length: 100 }),
    emergencyRelation: varchar('emergency_relation', { length: 30 }),
    emergencyPhone: varchar('emergency_phone', { length: 20 }),
    emergencyAlternatePhone: varchar('emergency_alternate_phone', { length: 20 }),

    skills: text('skills')
      .array()
      .default(sql`'{}'::text[]`),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    check('chk_user_profiles_height_positive', sql`"height_cm" IS NULL OR "height_cm" > 0`),
    check('chk_user_profiles_weight_positive', sql`"weight_kg" IS NULL OR "weight_kg" > 0`),
  ],
);

// ╔══════════════════════════════════════════════╗
// ║           USER ADDRESSES TABLE               ║
// ╚══════════════════════════════════════════════╝
export const userAddresses = pgTable(
  'user_addresses',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    userId: uuid('user_id')
      .notNull()
      .references(() => users.id, { onDelete: 'cascade' }),
    type: addressTypeEnum('type').notNull(),
    line: varchar('line', { length: 150 }),
    landmark: varchar('landmark', { length: 100 }),
    city: varchar('city', { length: 50 }),
    district: varchar('district', { length: 50 }),
    state: varchar('state', { length: 50 }),
    country: varchar('country', { length: 50 }).default('India'),
    pincode: varchar('pincode', { length: 6 }),
    latitude: numeric('latitude', { precision: 10, scale: 7 }),
    longitude: numeric('longitude', { precision: 10, scale: 7 }),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    unique('uniq_user_addr_type').on(table.userId, table.type),
    index('idx_user_addr_state_city').on(table.state, table.city),
    check(
      'chk_user_addresses_coords',
      sql`("latitude" IS NULL OR ("latitude" >= -90 AND "latitude" <= 90)) AND ("longitude" IS NULL OR ("longitude" >= -180 AND "longitude" <= 180))`,
    ),
    check('chk_user_addresses_pincode', sql`"pincode" IS NULL OR length("pincode") = 6`),
  ],
);

// ╔══════════════════════════════════════════════╗
// ║         USER EDUCATIONS TABLE                ║
// ╚══════════════════════════════════════════════╝
export const userEducations = pgTable(
  'user_educations',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    userId: uuid('user_id')
      .notNull()
      .references(() => users.id, { onDelete: 'cascade' }),
    level: educationLevelEnum('level').notNull(),
    institutionName: varchar('institution_name', { length: 200 }).notNull(),
    boardOrUniversity: varchar('board_or_university', { length: 200 }),
    course: varchar('course', { length: 150 }),
    specialization: varchar('specialization', { length: 150 }),
    enrollmentNumber: varchar('enrollment_number', { length: 100 }),
    startDate: date('start_date', { mode: 'string' }).notNull(),
    endDate: date('end_date', { mode: 'string' }),
    isCurrent: boolean('is_current').default(false),
    scoreType: scoreTypeEnum('score_type').default(ScoreType.NONE),
    score: varchar('score', { length: 20 }),
    documentId: uuid('document_id').references((): AnyPgColumn => files.id, {
      onDelete: 'set null',
    }),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    index('idx_user_edu_user_level').on(table.userId, table.level),
    index('idx_user_educations_document_id').on(table.documentId),
    check('chk_user_educations_dates', sql`"end_date" IS NULL OR "end_date" >= "start_date"`),
  ],
);
