import { z } from 'zod';
import { MembershipStatus, MembershipRoleType, EmploymentType } from './membership.constants.js';
export const getByIdSchema = z.object({
    id: z.string().min(1, 'ID is required'),
});
export const membershipIdParamSchema = getByIdSchema;
export const listMiniSchema = z.object({
    status: z.nativeEnum(MembershipStatus).or(z.string()).optional(),
    campusId: z.string().optional(),
    organizationId: z.string().optional(),
    roleCategory: z.string().optional(),
    search: z.string().optional(),
    limit: z.string().or(z.number()).optional(),
    ids: z.string().optional(),
});
export const listSchema = z.object({
    cursor: z.string().optional(),
    limit: z.string().or(z.number()).optional(),
    status: z.nativeEnum(MembershipStatus).or(z.string()).optional(),
    campusId: z.string().optional(),
    organizationId: z.string().optional(),
    roleId: z.string().optional(),
    type: z.string().optional(),
    search: z.string().optional(),
    sortBy: z.string().optional(),
    sortOrder: z.string().optional(),
    userId: z.string().optional(),
});
export const createMembershipSchema = z.object({
    userId: z.string().min(1, 'User ID is required'),
    organizationId: z.string().min(1, 'Organization ID is required'),
    campusId: z.string().min(1, 'Campus ID is required'),
    roleId: z.string().min(1, 'Role ID is required'),
    roleType: z.nativeEnum(MembershipRoleType).optional(),
    employmentType: z.nativeEnum(EmploymentType).optional(),
    joiningDate: z.string().optional(),
    permissions: z.string().optional(),
    code: z.string().optional(),
    attendanceRequired: z.boolean().optional(),
    invitationNote: z.string().optional(),
});
export const createSchema = createMembershipSchema;
export const updateMembershipSchema = createMembershipSchema.partial().extend({
    status: z.nativeEnum(MembershipStatus).optional(),
});
export const updateSchema = updateMembershipSchema;
export const rejectSchema = z.object({
    reason: z.string().optional(),
});
export const suspendSchema = z.object({
    reason: z.string().min(1, 'Reason is required'),
});
export const revokeSchema = z.object({
    reason: z.string().min(1, 'Reason is required'),
});
export const deleteSchema = z.object({
    reason: z.string().optional(),
});
export const acceptInvitationSchema = z.object({});
export const rejectInvitationSchema = rejectSchema;
