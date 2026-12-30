CREATE TYPE "public"."address_type" AS ENUM('CURRENT', 'PERMANENT');--> statement-breakpoint
CREATE TYPE "public"."blood_group" AS ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-');--> statement-breakpoint
CREATE TYPE "public"."campus_status" AS ENUM('ACTIVE', 'INACTIVE', 'SUSPENDED', 'ARCHIVED');--> statement-breakpoint
CREATE TYPE "public"."delivery_mode" AS ENUM('ONSITE', 'ONLINE', 'HYBRID');--> statement-breakpoint
CREATE TYPE "public"."education_level" AS ENUM('NURSERY', 'LKG', 'UKG', 'PRIMARY', 'MIDDLE', 'SECONDARY', 'SENIOR_SECONDARY', 'GRADUATION', 'POST_GRADUATION', 'DOCTORATE', 'DIPLOMA', 'OTHER');--> statement-breakpoint
CREATE TYPE "public"."employment_type" AS ENUM('FULL_TIME', 'PART_TIME', 'CONTRACT', 'INTERN');--> statement-breakpoint
CREATE TYPE "public"."gender" AS ENUM('MALE', 'FEMALE', 'OTHER');--> statement-breakpoint
CREATE TYPE "public"."marital_status" AS ENUM('SINGLE', 'MARRIED', 'DIVORCED', 'WIDOWED', 'SEPARATED');--> statement-breakpoint
CREATE TYPE "public"."membership_role" AS ENUM('OWNER', 'ADMIN', 'TEACHER', 'STUDENT', 'STAFF', 'PARENT', 'CUSTOM');--> statement-breakpoint
CREATE TYPE "public"."membership_status" AS ENUM('INVITED', 'PENDING', 'ACTIVE', 'SUSPENDED', 'REJECTED', 'REVOKED');--> statement-breakpoint
CREATE TYPE "public"."nationality" AS ENUM('INDIAN', 'OTHER');--> statement-breakpoint
CREATE TYPE "public"."organization_status" AS ENUM('PENDING', 'ACTIVE', 'SUSPENDED', 'BLOCKED', 'ARCHIVED');--> statement-breakpoint
CREATE TYPE "public"."organization_type" AS ENUM('SCHOOL', 'COLLEGE', 'UNIVERSITY', 'INSTITUTE', 'COACHING', 'OTHER');--> statement-breakpoint
CREATE TYPE "public"."otp_purpose" AS ENUM('REGISTER', 'LOGIN', 'FORGOT_PASSWORD', 'CHANGE_PHONE', 'CHANGE_EMAIL', 'CHANGE_AADHAAR', 'CONTACT_VERIFICATION');--> statement-breakpoint
CREATE TYPE "public"."otp_status" AS ENUM('PENDING', 'VERIFIED', 'EXPIRED', 'FAILED', 'CONSUMED');--> statement-breakpoint
CREATE TYPE "public"."score_type" AS ENUM('NONE', 'PERCENTAGE', 'CGPA', 'GPA', 'GRADE');--> statement-breakpoint
CREATE TYPE "public"."session_status" AS ENUM('ACTIVE', 'EXPIRED', 'REVOKED', 'USER_BLOCKED', 'USER_SUSPENDED', 'USER_DELETED', 'ORG_BLOCKED', 'ORG_SUSPENDED', 'CAMPUS_BLOCKED', 'CAMPUS_SUSPENDED', 'MEMBERSHIP_BLOCKED', 'MEMBERSHIP_SUSPENDED', 'MEMBERSHIP_REVOKED');--> statement-breakpoint
CREATE TYPE "public"."user_status" AS ENUM('ACTIVE', 'BLOCKED', 'SUSPENDED', 'DELETED');--> statement-breakpoint
CREATE TABLE "campuses" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"organization_id" uuid NOT NULL,
	"name" varchar(100) NOT NULL,
	"code" varchar(20) NOT NULL,
	"status" "campus_status" DEFAULT 'ACTIVE' NOT NULL,
	"is_main_campus" boolean DEFAULT false NOT NULL,
	"created_by" uuid NOT NULL,
	"updated_by" uuid,
	"deleted_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "file_assets" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"file_id" uuid NOT NULL,
	"asset_type" varchar(20) NOT NULL,
	"variant_name" varchar(50) DEFAULT 'original' NOT NULL,
	"storage_key" varchar(500) NOT NULL,
	"bucket" varchar(100) NOT NULL,
	"provider" varchar(20) DEFAULT 'S3' NOT NULL,
	"mime_type" varchar(100) NOT NULL,
	"size_bytes" bigint NOT NULL,
	"checksum_sha256" varchar(64),
	"width" integer,
	"height" integer,
	"status" varchar(20) DEFAULT 'READY' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "file_assets_storage_key_unique" UNIQUE("storage_key"),
	CONSTRAINT "chk_file_assets_size_positive" CHECK ("size_bytes" >= 0),
	CONSTRAINT "chk_file_assets_dimensions" CHECK (("width" IS NULL OR "width" > 0) AND ("height" IS NULL OR "height" > 0))
);
--> statement-breakpoint
CREATE TABLE "file_links" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"file_id" uuid NOT NULL,
	"resource_type" varchar(50) NOT NULL,
	"resource_id" uuid NOT NULL,
	"purpose" varchar(50) DEFAULT 'ATTACHMENT' NOT NULL,
	"sort_order" integer DEFAULT 0 NOT NULL,
	"created_by" uuid,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "file_shares" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"file_id" uuid NOT NULL,
	"shared_by_user_id" uuid NOT NULL,
	"shared_with_user_id" uuid NOT NULL,
	"permission_level" varchar(20) DEFAULT 'VIEW' NOT NULL,
	"expires_at" timestamp with time zone,
	"revoked_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "chk_file_shares_no_self_share" CHECK ("shared_by_user_id" != "shared_with_user_id")
);
--> statement-breakpoint
CREATE TABLE "file_storage_quotas" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"owner_scope" varchar(20) NOT NULL,
	"owner_id" uuid NOT NULL,
	"max_bytes" bigint NOT NULL,
	"reserved_bytes" bigint DEFAULT 0 NOT NULL,
	"used_bytes" bigint DEFAULT 0 NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "chk_quotas_non_negative" CHECK ("reserved_bytes" >= 0 AND "used_bytes" >= 0),
	CONSTRAINT "chk_quotas_max_bytes_positive" CHECK ("max_bytes" >= 0)
);
--> statement-breakpoint
CREATE TABLE "file_upload_sessions" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"file_id" uuid NOT NULL,
	"upload_type" varchar(20) NOT NULL,
	"s3_upload_id" varchar(255),
	"storage_key" varchar(500) NOT NULL,
	"reserved_bytes" bigint NOT NULL,
	"owner_scope" varchar(20) NOT NULL,
	"owner_user_id" uuid,
	"owner_organization_id" uuid,
	"status" varchar(20) DEFAULT 'ACTIVE' NOT NULL,
	"expires_at" timestamp with time zone NOT NULL,
	"completed_at" timestamp with time zone,
	"created_by" uuid,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "chk_upload_sessions_reserved_bytes" CHECK ("reserved_bytes" >= 0),
	CONSTRAINT "chk_upload_session_owner_scope" CHECK (("owner_scope" = 'USER' AND "owner_user_id" IS NOT NULL AND "owner_organization_id" IS NULL) OR ("owner_scope" = 'ORGANIZATION' AND "owner_organization_id" IS NOT NULL AND "owner_user_id" IS NULL))
);
--> statement-breakpoint
CREATE TABLE "files" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"original_name" varchar(255) NOT NULL,
	"purpose" varchar(50) NOT NULL,
	"owner_scope" varchar(20) NOT NULL,
	"owner_user_id" uuid,
	"owner_organization_id" uuid,
	"created_by" uuid,
	"status" varchar(30) DEFAULT 'PENDING_UPLOAD' NOT NULL,
	"visibility" varchar(20) DEFAULT 'PRIVATE' NOT NULL,
	"extension" varchar(20) NOT NULL,
	"mime_type" varchar(100) NOT NULL,
	"total_accounted_size_bytes" bigint DEFAULT 0 NOT NULL,
	"checksum_sha256" varchar(64),
	"expires_at" timestamp with time zone,
	"metadata" jsonb DEFAULT '{}'::jsonb,
	"deleted_at" timestamp with time zone,
	"deleted_by" uuid,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "chk_file_owner_scope_exclusivity" CHECK (("owner_scope" = 'USER' AND "owner_user_id" IS NOT NULL AND "owner_organization_id" IS NULL) OR ("owner_scope" = 'ORGANIZATION' AND "owner_organization_id" IS NOT NULL AND "owner_user_id" IS NULL)),
	CONSTRAINT "chk_files_size_non_negative" CHECK ("total_accounted_size_bytes" >= 0)
);
--> statement-breakpoint
CREATE TABLE "memberships" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"organization_id" uuid NOT NULL,
	"campus_id" uuid NOT NULL,
	"role_id" uuid NOT NULL,
	"role_type" "membership_role" DEFAULT 'STUDENT' NOT NULL,
	"status" "membership_status" DEFAULT 'ACTIVE' NOT NULL,
	"employment_type" "employment_type",
	"joining_date" date,
	"created_by" uuid,
	"updated_by" uuid,
	"deleted_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "organizations" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"name" varchar(100) NOT NULL,
	"code" varchar(20) NOT NULL,
	"status" "organization_status" DEFAULT 'PENDING' NOT NULL,
	"type" "organization_type" NOT NULL,
	"delivery_mode" "delivery_mode" DEFAULT 'ONSITE' NOT NULL,
	"verified" boolean DEFAULT false NOT NULL,
	"tagline" varchar(100),
	"logo_id" uuid,
	"established_at" date,
	"description" varchar(2000),
	"created_by" uuid NOT NULL,
	"updated_by" uuid,
	"deleted_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "otp_logs" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"phone" varchar(20) NOT NULL,
	"purpose" "otp_purpose" NOT NULL,
	"status" "otp_status" DEFAULT 'PENDING' NOT NULL,
	"attempts" smallint DEFAULT 0 NOT NULL,
	"ip_address" varchar(45),
	"user_agent" text,
	"verified_at" timestamp with time zone,
	"expires_at" timestamp with time zone NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "chk_otp_logs_attempts_non_negative" CHECK ("attempts" >= 0)
);
--> statement-breakpoint
CREATE TABLE "permissions" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"global" text DEFAULT '0' NOT NULL,
	"organization_permissions" jsonb DEFAULT '{}'::jsonb NOT NULL,
	"memberships" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "permissions_user_id_unique" UNIQUE("user_id")
);
--> statement-breakpoint
CREATE TABLE "roles" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"organization_id" uuid NOT NULL,
	"campus_id" uuid NOT NULL,
	"name" varchar(50) NOT NULL,
	"code" varchar(50) NOT NULL,
	"description" varchar(200),
	"attendance_required" boolean DEFAULT false NOT NULL,
	"permissions_bitmask" varchar(255) DEFAULT '0' NOT NULL,
	"created_by" uuid,
	"updated_by" uuid,
	"deleted_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "sessions" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"token_hash" varchar(64) NOT NULL,
	"membership_id" uuid,
	"role_id" uuid,
	"organization_id" uuid,
	"campus_id" uuid,
	"device_id" varchar(100) NOT NULL,
	"device_name" varchar(100),
	"ip_address" varchar(45),
	"user_agent" text,
	"is_admin" boolean DEFAULT false NOT NULL,
	"status" "session_status" DEFAULT 'ACTIVE' NOT NULL,
	"permissions" text DEFAULT '0' NOT NULL,
	"organization_permissions" jsonb DEFAULT '{}'::jsonb NOT NULL,
	"last_activity_at" timestamp with time zone DEFAULT now() NOT NULL,
	"expires_at" timestamp with time zone NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "sessions_token_hash_unique" UNIQUE("token_hash")
);
--> statement-breakpoint
CREATE TABLE "user_addresses" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"type" "address_type" NOT NULL,
	"line" varchar(150),
	"landmark" varchar(100),
	"city" varchar(50),
	"district" varchar(50),
	"state" varchar(50),
	"country" varchar(50) DEFAULT 'India',
	"pincode" varchar(6),
	"latitude" numeric(10, 7),
	"longitude" numeric(10, 7),
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "uniq_user_addr_type" UNIQUE("user_id","type"),
	CONSTRAINT "chk_user_addresses_coords" CHECK (("latitude" IS NULL OR ("latitude" >= -90 AND "latitude" <= 90)) AND ("longitude" IS NULL OR ("longitude" >= -180 AND "longitude" <= 180))),
	CONSTRAINT "chk_user_addresses_pincode" CHECK ("pincode" IS NULL OR length("pincode") = 6)
);
--> statement-breakpoint
CREATE TABLE "user_educations" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"level" "education_level" NOT NULL,
	"institution_name" varchar(200) NOT NULL,
	"board_or_university" varchar(200),
	"course" varchar(150),
	"specialization" varchar(150),
	"enrollment_number" varchar(100),
	"start_date" date NOT NULL,
	"end_date" date,
	"is_current" boolean DEFAULT false,
	"score_type" "score_type" DEFAULT 'NONE',
	"score" varchar(20),
	"document_id" uuid,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "chk_user_educations_dates" CHECK ("end_date" IS NULL OR "end_date" >= "start_date")
);
--> statement-breakpoint
CREATE TABLE "user_profiles" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"bio" varchar(200) DEFAULT '',
	"marital_status" "marital_status",
	"nationality" "nationality" DEFAULT 'INDIAN',
	"religion" varchar(50),
	"caste_category" varchar(20),
	"blood_group" "blood_group",
	"disability" boolean DEFAULT false,
	"languages" text[] DEFAULT '{}'::text[],
	"height_cm" numeric(5, 1),
	"weight_kg" numeric(5, 1),
	"allergies" text[] DEFAULT '{}'::text[],
	"father_name" varchar(100),
	"father_phone" varchar(20),
	"father_relation" varchar(30),
	"father_qualification" varchar(50),
	"father_occupation" varchar(50),
	"father_income" varchar(50),
	"mother_name" varchar(100),
	"mother_phone" varchar(20),
	"mother_relation" varchar(30),
	"mother_qualification" varchar(50),
	"mother_occupation" varchar(50),
	"mother_income" varchar(50),
	"emergency_name" varchar(100),
	"emergency_relation" varchar(30),
	"emergency_phone" varchar(20),
	"emergency_alternate_phone" varchar(20),
	"skills" text[] DEFAULT '{}'::text[],
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "user_profiles_user_id_unique" UNIQUE("user_id"),
	CONSTRAINT "chk_user_profiles_height_positive" CHECK ("height_cm" IS NULL OR "height_cm" > 0),
	CONSTRAINT "chk_user_profiles_weight_positive" CHECK ("weight_kg" IS NULL OR "weight_kg" > 0)
);
--> statement-breakpoint
CREATE TABLE "users" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"name" varchar(100) NOT NULL,
	"username" varchar(30) NOT NULL,
	"aadhaar_hash" varchar(128) NOT NULL,
	"email" varchar(100),
	"phone" varchar(20) NOT NULL,
	"avatar_id" uuid,
	"password_hash" varchar(255) NOT NULL,
	"gender" "gender" NOT NULL,
	"dob" date NOT NULL,
	"is_private" boolean DEFAULT false NOT NULL,
	"is_verified" boolean DEFAULT false NOT NULL,
	"status" "user_status" DEFAULT 'ACTIVE' NOT NULL,
	"status_reason" varchar(500),
	"suspended_until" timestamp with time zone,
	"is_admin" boolean DEFAULT false NOT NULL,
	"deleted_at" timestamp with time zone,
	"created_by" uuid,
	"updated_by" uuid,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "chk_users_phone_min_len" CHECK (length("phone") >= 10)
);
--> statement-breakpoint
CREATE TABLE "erp_academic_periods" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"organization_id" uuid NOT NULL,
	"campus_id" uuid,
	"name" varchar(100) NOT NULL,
	"code" varchar(20) NOT NULL,
	"start_date" date NOT NULL,
	"end_date" date NOT NULL,
	"is_current" boolean DEFAULT false NOT NULL,
	"created_by" uuid,
	"updated_by" uuid,
	"deleted_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "chk_academic_period_dates" CHECK ("end_date" >= "start_date")
);
--> statement-breakpoint
ALTER TABLE "campuses" ADD CONSTRAINT "campuses_organization_id_organizations_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organizations"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "campuses" ADD CONSTRAINT "campuses_created_by_users_id_fk" FOREIGN KEY ("created_by") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "campuses" ADD CONSTRAINT "campuses_updated_by_users_id_fk" FOREIGN KEY ("updated_by") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "file_assets" ADD CONSTRAINT "file_assets_file_id_files_id_fk" FOREIGN KEY ("file_id") REFERENCES "public"."files"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "file_links" ADD CONSTRAINT "file_links_file_id_files_id_fk" FOREIGN KEY ("file_id") REFERENCES "public"."files"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "file_links" ADD CONSTRAINT "file_links_created_by_users_id_fk" FOREIGN KEY ("created_by") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "file_shares" ADD CONSTRAINT "file_shares_file_id_files_id_fk" FOREIGN KEY ("file_id") REFERENCES "public"."files"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "file_shares" ADD CONSTRAINT "file_shares_shared_by_user_id_users_id_fk" FOREIGN KEY ("shared_by_user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "file_shares" ADD CONSTRAINT "file_shares_shared_with_user_id_users_id_fk" FOREIGN KEY ("shared_with_user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "file_upload_sessions" ADD CONSTRAINT "file_upload_sessions_file_id_files_id_fk" FOREIGN KEY ("file_id") REFERENCES "public"."files"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "file_upload_sessions" ADD CONSTRAINT "file_upload_sessions_owner_user_id_users_id_fk" FOREIGN KEY ("owner_user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "file_upload_sessions" ADD CONSTRAINT "file_upload_sessions_owner_organization_id_organizations_id_fk" FOREIGN KEY ("owner_organization_id") REFERENCES "public"."organizations"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "file_upload_sessions" ADD CONSTRAINT "file_upload_sessions_created_by_users_id_fk" FOREIGN KEY ("created_by") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "files" ADD CONSTRAINT "files_owner_user_id_users_id_fk" FOREIGN KEY ("owner_user_id") REFERENCES "public"."users"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "files" ADD CONSTRAINT "files_owner_organization_id_organizations_id_fk" FOREIGN KEY ("owner_organization_id") REFERENCES "public"."organizations"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "files" ADD CONSTRAINT "files_created_by_users_id_fk" FOREIGN KEY ("created_by") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "files" ADD CONSTRAINT "files_deleted_by_users_id_fk" FOREIGN KEY ("deleted_by") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "memberships" ADD CONSTRAINT "memberships_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "memberships" ADD CONSTRAINT "memberships_organization_id_organizations_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organizations"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "memberships" ADD CONSTRAINT "memberships_campus_id_campuses_id_fk" FOREIGN KEY ("campus_id") REFERENCES "public"."campuses"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "memberships" ADD CONSTRAINT "memberships_role_id_roles_id_fk" FOREIGN KEY ("role_id") REFERENCES "public"."roles"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "memberships" ADD CONSTRAINT "memberships_created_by_users_id_fk" FOREIGN KEY ("created_by") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "memberships" ADD CONSTRAINT "memberships_updated_by_users_id_fk" FOREIGN KEY ("updated_by") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "organizations" ADD CONSTRAINT "organizations_logo_id_files_id_fk" FOREIGN KEY ("logo_id") REFERENCES "public"."files"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "organizations" ADD CONSTRAINT "organizations_created_by_users_id_fk" FOREIGN KEY ("created_by") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "organizations" ADD CONSTRAINT "organizations_updated_by_users_id_fk" FOREIGN KEY ("updated_by") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "permissions" ADD CONSTRAINT "permissions_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "roles" ADD CONSTRAINT "roles_organization_id_organizations_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organizations"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "roles" ADD CONSTRAINT "roles_campus_id_campuses_id_fk" FOREIGN KEY ("campus_id") REFERENCES "public"."campuses"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "roles" ADD CONSTRAINT "roles_created_by_users_id_fk" FOREIGN KEY ("created_by") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "roles" ADD CONSTRAINT "roles_updated_by_users_id_fk" FOREIGN KEY ("updated_by") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sessions" ADD CONSTRAINT "sessions_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sessions" ADD CONSTRAINT "sessions_membership_id_memberships_id_fk" FOREIGN KEY ("membership_id") REFERENCES "public"."memberships"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sessions" ADD CONSTRAINT "sessions_role_id_roles_id_fk" FOREIGN KEY ("role_id") REFERENCES "public"."roles"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sessions" ADD CONSTRAINT "sessions_organization_id_organizations_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organizations"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sessions" ADD CONSTRAINT "sessions_campus_id_campuses_id_fk" FOREIGN KEY ("campus_id") REFERENCES "public"."campuses"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "user_addresses" ADD CONSTRAINT "user_addresses_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "user_educations" ADD CONSTRAINT "user_educations_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "user_educations" ADD CONSTRAINT "user_educations_document_id_files_id_fk" FOREIGN KEY ("document_id") REFERENCES "public"."files"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "user_profiles" ADD CONSTRAINT "user_profiles_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "users" ADD CONSTRAINT "users_avatar_id_files_id_fk" FOREIGN KEY ("avatar_id") REFERENCES "public"."files"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "users" ADD CONSTRAINT "users_created_by_users_id_fk" FOREIGN KEY ("created_by") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "users" ADD CONSTRAINT "users_updated_by_users_id_fk" FOREIGN KEY ("updated_by") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "erp_academic_periods" ADD CONSTRAINT "erp_academic_periods_organization_id_organizations_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organizations"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "erp_academic_periods" ADD CONSTRAINT "erp_academic_periods_campus_id_campuses_id_fk" FOREIGN KEY ("campus_id") REFERENCES "public"."campuses"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "erp_academic_periods" ADD CONSTRAINT "erp_academic_periods_created_by_users_id_fk" FOREIGN KEY ("created_by") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "erp_academic_periods" ADD CONSTRAINT "erp_academic_periods_updated_by_users_id_fk" FOREIGN KEY ("updated_by") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
CREATE UNIQUE INDEX "uniq_campus_organization_code_active" ON "campuses" USING btree ("organization_id","code") WHERE deleted_at IS NULL;--> statement-breakpoint
CREATE UNIQUE INDEX "uniq_campus_main_per_org" ON "campuses" USING btree ("organization_id") WHERE is_main_campus = TRUE AND deleted_at IS NULL;--> statement-breakpoint
CREATE INDEX "idx_campus_organization_status" ON "campuses" USING btree ("organization_id","status");--> statement-breakpoint
CREATE INDEX "idx_campuses_created_by" ON "campuses" USING btree ("created_by");--> statement-breakpoint
CREATE UNIQUE INDEX "idx_file_assets_file_variant" ON "file_assets" USING btree ("file_id","variant_name");--> statement-breakpoint
CREATE INDEX "idx_file_links_resource" ON "file_links" USING btree ("resource_type","resource_id");--> statement-breakpoint
CREATE INDEX "idx_file_links_created_by" ON "file_links" USING btree ("created_by");--> statement-breakpoint
CREATE UNIQUE INDEX "idx_file_links_unique_assoc" ON "file_links" USING btree ("file_id","resource_type","resource_id","purpose");--> statement-breakpoint
CREATE INDEX "idx_file_shares_recipient" ON "file_shares" USING btree ("shared_with_user_id") WHERE revoked_at IS NULL;--> statement-breakpoint
CREATE INDEX "idx_file_shares_file" ON "file_shares" USING btree ("file_id");--> statement-breakpoint
CREATE UNIQUE INDEX "idx_file_shares_unique_active" ON "file_shares" USING btree ("file_id","shared_with_user_id") WHERE revoked_at IS NULL;--> statement-breakpoint
CREATE UNIQUE INDEX "idx_quotas_owner" ON "file_storage_quotas" USING btree ("owner_scope","owner_id");--> statement-breakpoint
CREATE INDEX "idx_upload_sessions_status_expiry" ON "file_upload_sessions" USING btree ("status","expires_at");--> statement-breakpoint
CREATE INDEX "idx_upload_sessions_file_id" ON "file_upload_sessions" USING btree ("file_id");--> statement-breakpoint
CREATE INDEX "idx_upload_sessions_creator_active" ON "file_upload_sessions" USING btree ("created_by","status");--> statement-breakpoint
CREATE INDEX "idx_files_extension" ON "files" USING btree ("extension");--> statement-breakpoint
CREATE INDEX "idx_files_owner_user" ON "files" USING btree ("owner_user_id") WHERE deleted_at IS NULL;--> statement-breakpoint
CREATE INDEX "idx_files_owner_org_purpose" ON "files" USING btree ("owner_organization_id","purpose") WHERE deleted_at IS NULL;--> statement-breakpoint
CREATE INDEX "idx_files_status_created" ON "files" USING btree ("status","created_at") WHERE deleted_at IS NULL;--> statement-breakpoint
CREATE INDEX "idx_files_purpose" ON "files" USING btree ("purpose");--> statement-breakpoint
CREATE INDEX "idx_files_created_by" ON "files" USING btree ("created_by") WHERE deleted_at IS NULL;--> statement-breakpoint
CREATE INDEX "idx_files_retention_expiry" ON "files" USING btree ("expires_at") WHERE deleted_at IS NULL AND expires_at IS NOT NULL;--> statement-breakpoint
CREATE UNIQUE INDEX "uniq_membership_active" ON "memberships" USING btree ("user_id","organization_id","campus_id") WHERE deleted_at IS NULL;--> statement-breakpoint
CREATE INDEX "idx_memberships_user" ON "memberships" USING btree ("user_id","status");--> statement-breakpoint
CREATE INDEX "idx_memberships_organization" ON "memberships" USING btree ("organization_id","status");--> statement-breakpoint
CREATE INDEX "idx_memberships_campus_status" ON "memberships" USING btree ("campus_id","status") WHERE deleted_at IS NULL;--> statement-breakpoint
CREATE INDEX "idx_memberships_role_id" ON "memberships" USING btree ("role_id");--> statement-breakpoint
CREATE INDEX "idx_memberships_created_by" ON "memberships" USING btree ("created_by");--> statement-breakpoint
CREATE UNIQUE INDEX "uniq_organizations_code_active" ON "organizations" USING btree ("code") WHERE deleted_at IS NULL;--> statement-breakpoint
CREATE INDEX "idx_organization_status_created" ON "organizations" USING btree ("status","created_at","id");--> statement-breakpoint
CREATE INDEX "idx_organization_type_status" ON "organizations" USING btree ("type","status","id");--> statement-breakpoint
CREATE INDEX "idx_organizations_logo_id" ON "organizations" USING btree ("logo_id");--> statement-breakpoint
CREATE INDEX "idx_organizations_created_by" ON "organizations" USING btree ("created_by");--> statement-breakpoint
CREATE INDEX "idx_otp_logs_phone_purpose_created" ON "otp_logs" USING btree ("phone","purpose","created_at");--> statement-breakpoint
CREATE UNIQUE INDEX "uniq_roles_campus_code_active" ON "roles" USING btree ("campus_id","code") WHERE deleted_at IS NULL;--> statement-breakpoint
CREATE INDEX "idx_roles_organization" ON "roles" USING btree ("organization_id");--> statement-breakpoint
CREATE INDEX "idx_roles_campus" ON "roles" USING btree ("campus_id");--> statement-breakpoint
CREATE INDEX "idx_roles_created_by" ON "roles" USING btree ("created_by");--> statement-breakpoint
CREATE INDEX "idx_sessions_user_status" ON "sessions" USING btree ("user_id","status");--> statement-breakpoint
CREATE INDEX "idx_sessions_organization_status" ON "sessions" USING btree ("organization_id","status");--> statement-breakpoint
CREATE INDEX "idx_sessions_membership_status" ON "sessions" USING btree ("membership_id","status");--> statement-breakpoint
CREATE INDEX "idx_sessions_user_device" ON "sessions" USING btree ("user_id","device_id");--> statement-breakpoint
CREATE INDEX "idx_sessions_campus_id" ON "sessions" USING btree ("campus_id");--> statement-breakpoint
CREATE INDEX "idx_sessions_role_id" ON "sessions" USING btree ("role_id");--> statement-breakpoint
CREATE INDEX "idx_sessions_expires_at" ON "sessions" USING btree ("expires_at");--> statement-breakpoint
CREATE INDEX "idx_user_addr_state_city" ON "user_addresses" USING btree ("state","city");--> statement-breakpoint
CREATE INDEX "idx_user_edu_user_level" ON "user_educations" USING btree ("user_id","level");--> statement-breakpoint
CREATE INDEX "idx_user_educations_document_id" ON "user_educations" USING btree ("document_id");--> statement-breakpoint
CREATE UNIQUE INDEX "uniq_users_username_active" ON "users" USING btree ("username") WHERE deleted_at IS NULL;--> statement-breakpoint
CREATE UNIQUE INDEX "uniq_users_aadhaar_hash_active" ON "users" USING btree ("aadhaar_hash") WHERE deleted_at IS NULL;--> statement-breakpoint
CREATE UNIQUE INDEX "uniq_users_phone_active" ON "users" USING btree ("phone") WHERE deleted_at IS NULL;--> statement-breakpoint
CREATE UNIQUE INDEX "uniq_users_email_active" ON "users" USING btree ("email") WHERE deleted_at IS NULL AND email IS NOT NULL;--> statement-breakpoint
CREATE INDEX "idx_users_status_deleted" ON "users" USING btree ("status","deleted_at");--> statement-breakpoint
CREATE INDEX "idx_users_admin_active" ON "users" USING btree ("is_admin") WHERE is_admin = TRUE AND deleted_at IS NULL;--> statement-breakpoint
CREATE INDEX "idx_users_status_created" ON "users" USING btree ("status","created_at","id");--> statement-breakpoint
CREATE INDEX "idx_users_avatar_id" ON "users" USING btree ("avatar_id");--> statement-breakpoint
CREATE UNIQUE INDEX "uniq_academic_periods_code_active" ON "erp_academic_periods" USING btree ("organization_id","code") WHERE deleted_at IS NULL;--> statement-breakpoint
CREATE UNIQUE INDEX "uniq_academic_periods_current_campus" ON "erp_academic_periods" USING btree ("campus_id") WHERE is_current = TRUE AND deleted_at IS NULL AND campus_id IS NOT NULL;--> statement-breakpoint
CREATE UNIQUE INDEX "uniq_academic_periods_current_org" ON "erp_academic_periods" USING btree ("organization_id") WHERE is_current = TRUE AND deleted_at IS NULL AND campus_id IS NULL;--> statement-breakpoint
CREATE INDEX "idx_academic_periods_organization" ON "erp_academic_periods" USING btree ("organization_id");--> statement-breakpoint
CREATE INDEX "idx_academic_periods_campus_current" ON "erp_academic_periods" USING btree ("campus_id","is_current") WHERE deleted_at IS NULL;--> statement-breakpoint
CREATE INDEX "idx_academic_periods_created_by" ON "erp_academic_periods" USING btree ("created_by");--> statement-breakpoint
CREATE INDEX "idx_academic_periods_updated_by" ON "erp_academic_periods" USING btree ("updated_by");