import { pgEnum } from 'drizzle-orm/pg-core';
import {
  UserStatus,
  Gender,
  MaritalStatus,
  Nationality,
  BloodGroup,
  ScoreType,
  EducationLevel,
  AddressType,
} from '../../modules/core/identity/user/user.enums.js';
import { SessionStatus } from '../../modules/core/identity/session/session.enums.js';
import {
  OrganizationStatus,
  OrganizationType,
  DeliveryMode,
} from '../../modules/core/tenant/organization/organization.enums.js';
import { CampusStatus } from '../../modules/core/tenant/campus/campus.enums.js';
import {
  MembershipStatus,
  MembershipRole,
  EmploymentType,
} from '../../modules/core/tenant/membership/membership.enums.js';
import { OtpPurpose, OtpStatus } from '../../modules/core/identity/otp/otp.enums.js';

// Helper to cast Object.values to Drizzle tuple type requirement
const toPgEnumValues = <T extends string>(enumObj: Record<string, T>): [T, ...T[]] => {
  return Object.values(enumObj) as [T, ...T[]];
};

// Core Identity Enums
export const userStatusEnum = pgEnum('user_status', toPgEnumValues(UserStatus));
export const genderEnum = pgEnum('gender', toPgEnumValues(Gender));
export const sessionStatusEnum = pgEnum('session_status', toPgEnumValues(SessionStatus));

// Core Tenant Enums
export const organizationStatusEnum = pgEnum(
  'organization_status',
  toPgEnumValues(OrganizationStatus),
);
export const organizationTypeEnum = pgEnum('organization_type', toPgEnumValues(OrganizationType));
export const deliveryModeEnum = pgEnum('delivery_mode', toPgEnumValues(DeliveryMode));
export const campusStatusEnum = pgEnum('campus_status', toPgEnumValues(CampusStatus));
export const membershipStatusEnum = pgEnum('membership_status', toPgEnumValues(MembershipStatus));
export const membershipRoleEnum = pgEnum('membership_role', toPgEnumValues(MembershipRole));
export const employmentTypeEnum = pgEnum('employment_type', toPgEnumValues(EmploymentType));

// Profile Enums
export const maritalStatusEnum = pgEnum('marital_status', toPgEnumValues(MaritalStatus));
export const nationalityEnum = pgEnum('nationality', toPgEnumValues(Nationality));
export const bloodGroupEnum = pgEnum('blood_group', toPgEnumValues(BloodGroup));
export const scoreTypeEnum = pgEnum('score_type', toPgEnumValues(ScoreType));
export const educationLevelEnum = pgEnum('education_level', toPgEnumValues(EducationLevel));
export const addressTypeEnum = pgEnum('address_type', toPgEnumValues(AddressType));

// OTP Enums
export const otpPurposeEnum = pgEnum('otp_purpose', toPgEnumValues(OtpPurpose));
export const otpStatusEnum = pgEnum('otp_status', toPgEnumValues(OtpStatus));
