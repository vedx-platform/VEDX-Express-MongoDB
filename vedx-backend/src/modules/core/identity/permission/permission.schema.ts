import { z } from 'zod';

export const checkPermissionSchema = z
  .object({
    userBitmask: z.union([z.string(), z.number()]).optional(),
    requiredBitmask: z.union([z.string(), z.number()]).optional(),
    permissions: z.union([z.string(), z.number()]).optional(),
    requiredBit: z.union([z.string(), z.number()]).optional(),
  })
  .refine(
    (data) =>
      (data.userBitmask !== undefined || data.permissions !== undefined) &&
      (data.requiredBitmask !== undefined || data.requiredBit !== undefined),
    {
      message:
        'Both user bitmask (userBitmask or permissions) and required bitmask (requiredBitmask or requiredBit) must be provided',
    },
  );

export const getPermissionSchema = z.object({
  id: z.string().min(1, 'ID is required'),
});

export const setGlobalPermissionsSchema = z.object({
  permissions: z.string().regex(/^\d+$/, 'Permissions bitmask must be a numeric string'),
});

export const organizationPermissionsParamsSchema = z.object({
  id: z.string().min(1, 'ID is required'),
  organizationId: z.string().min(1, 'Organization ID is required'),
});

export const setOrganizationPermissionsSchema = z.object({
  permissions: z.string().regex(/^\d+$/, 'Permissions bitmask must be a numeric string'),
});

export const membershipPermissionsParamsSchema = z.object({
  id: z.string().min(1, 'Membership ID is required'),
});

export const setMembershipPermissionsSchema = z.object({
  permissions: z.string().regex(/^\d+$/, 'Permissions bitmask must be a numeric string'),
});

// ── Inferred Types ────────────────────────────────────────────────────────────
export type CheckPermissionInput = z.infer<typeof checkPermissionSchema>;
export type GetPermissionParams = z.infer<typeof getPermissionSchema>;
export type SetGlobalPermissionsBody = z.infer<typeof setGlobalPermissionsSchema>;
export type OrganizationPermissionsParams = z.infer<typeof organizationPermissionsParamsSchema>;
export type SetOrganizationPermissionsBody = z.infer<typeof setOrganizationPermissionsSchema>;
export type MembershipPermissionsParams = z.infer<typeof membershipPermissionsParamsSchema>;
export type SetMembershipPermissionsBody = z.infer<typeof setMembershipPermissionsSchema>;
