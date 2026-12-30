import { UserRole } from '../user/index.js';
import { Role } from '../../tenant/role/index.js';
/**
 * Scope values for the 2-bit scope field inside each permission slot.
 * 3-bit slot layout: [bit2 bit1] = scope, [bit0] = allow
 */
export const Scope = Object.freeze({
    SELF: 0n,
    CAMPUS: 1n,
    ORGANIZATION: 2n,
    ORG: 2n,
    SYSTEM: 3n,
});
/**
 * Permission bit indices — one integer per permission action.
 * Used as the first argument to authorize() on every route.
 */
export const Permission = Object.freeze({
    // ── USER ────────────────────────────────────────────────────────────
    USER_CREATE: 1,
    USER_READ: 2,
    USER_READ_PRIVATE: 3,
    USER_UPDATE: 4,
    USER_DELETE: 5,
    USER_BLOCK: 6,
    USER_SUSPEND: 7,
    USER_ACTIVATE: 8,
    USER_RESTORE: 9,
    USER_PRIVACY_UPDATE: 10,
    USER_PERMISSION_UPDATE: 11,
    // ── ORGANIZATION ────────────────────────────────────────────────────
    ORGANIZATION_CREATE: 12,
    ORGANIZATION_READ: 13,
    ORGANIZATION_READ_PRIVATE: 14,
    ORGANIZATION_UPDATE: 15,
    ORGANIZATION_DELETE: 16,
    ORGANIZATION_VERIFY: 17,
    ORGANIZATION_SUSPEND: 18,
    ORGANIZATION_ACTIVATE: 19,
    ORGANIZATION_FEATURES_UPDATE: 20,
    ORGANIZATION_PERMISSION_UPDATE: 21,
    // ── CAMPUS ──────────────────────────────────────────────────────────
    CAMPUS_CREATE: 22,
    CAMPUS_READ: 23,
    CAMPUS_READ_PRIVATE: 24,
    CAMPUS_UPDATE: 25,
    CAMPUS_DELETE: 26,
    // ── ROLE ────────────────────────────────────────────────────────────
    ROLE_CREATE: 27,
    ROLE_READ: 28,
    ROLE_READ_PRIVATE: 29,
    ROLE_UPDATE: 30,
    ROLE_DELETE: 31,
    ROLE_UPDATE_SYSTEM_ROLE: 32,
    // ── MEMBERSHIP ──────────────────────────────────────────────────────
    MEMBERSHIP_CREATE: 33,
    MEMBERSHIP_READ: 34,
    MEMBERSHIP_READ_PRIVATE: 35,
    MEMBERSHIP_UPDATE: 36,
    MEMBERSHIP_DELETE: 37,
    MEMBERSHIP_STATUS_UPDATE: 38,
    MEMBERSHIP_PERMISSION_UPDATE: 39,
    // ── ACADEMIC PERIOD ─────────────────────────────────────────────────
    ACADEMIC_PERIOD_CREATE: 40,
    ACADEMIC_PERIOD_READ: 41,
    ACADEMIC_PERIOD_UPDATE: 42,
    ACADEMIC_PERIOD_DELETE: 43,
    // ── FILE MODULE ─────────────────────────────────────────────────────
    FILE_CREATE: 44,
    FILE_READ: 45,
    FILE_UPDATE: 46,
    FILE_DELETE: 47,
    FILE_SHARE: 48,
    FILE_LINK: 49,
    FILE_QUOTA_MANAGE: 50,
});
/**
 * Categories determine which scope set applies when validating a permission grant.
 */
export const PermissionCategory = Object.freeze({
    USER: 'User',
    MEMBERSHIP: 'Membership',
});
/** Highest permission bit index — used by bitmask loops */
export const MAX_PERMISSION_INDEX = Math.max(...Object.values(Permission));
/** Permission bitmask configuration */
export const PERMISSION_CONFIG = {
    SLOT_BITS: 3n,
    SLOT_MASK: 7n,
    ALLOW_BIT: 1n,
};
/**
 * Allowed scopes per permission action for each category.
 */
export const PermissionScopes = Object.freeze({
    // ── USER ──────────────────────────────────────────────────────────────────
    [Permission.USER_CREATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
    },
    [Permission.USER_READ]: {
        [PermissionCategory.USER]: [Scope.SELF, Scope.SYSTEM],
    },
    [Permission.USER_READ_PRIVATE]: {
        [PermissionCategory.USER]: [Scope.SELF, Scope.SYSTEM],
    },
    [Permission.USER_UPDATE]: {
        [PermissionCategory.USER]: [Scope.SELF, Scope.SYSTEM],
    },
    [Permission.USER_DELETE]: {
        [PermissionCategory.USER]: [Scope.SELF, Scope.SYSTEM],
    },
    [Permission.USER_BLOCK]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
    },
    [Permission.USER_SUSPEND]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
    },
    [Permission.USER_ACTIVATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
    },
    [Permission.USER_RESTORE]: {
        [PermissionCategory.USER]: [Scope.SELF, Scope.SYSTEM],
    },
    [Permission.USER_PRIVACY_UPDATE]: {
        [PermissionCategory.USER]: [Scope.SELF, Scope.SYSTEM],
    },
    [Permission.USER_PERMISSION_UPDATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
    },
    // ── ORGANIZATION ──────────────────────────────────────────────────────────
    [Permission.ORGANIZATION_CREATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
    },
    [Permission.ORGANIZATION_READ]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG],
    },
    [Permission.ORGANIZATION_READ_PRIVATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG],
    },
    [Permission.ORGANIZATION_UPDATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG],
    },
    [Permission.ORGANIZATION_DELETE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG],
    },
    [Permission.ORGANIZATION_VERIFY]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
    },
    [Permission.ORGANIZATION_SUSPEND]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
    },
    [Permission.ORGANIZATION_ACTIVATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
    },
    [Permission.ORGANIZATION_FEATURES_UPDATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG],
    },
    [Permission.ORGANIZATION_PERMISSION_UPDATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG],
    },
    // ── CAMPUS ────────────────────────────────────────────────────────────────
    [Permission.CAMPUS_CREATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG],
    },
    [Permission.CAMPUS_READ]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.CAMPUS, Scope.ORG],
    },
    [Permission.CAMPUS_READ_PRIVATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.CAMPUS, Scope.ORG],
    },
    [Permission.CAMPUS_UPDATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.CAMPUS, Scope.ORG],
    },
    [Permission.CAMPUS_DELETE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.CAMPUS, Scope.ORG],
    },
    // ── ROLE ──────────────────────────────────────────────────────────────────
    [Permission.ROLE_CREATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG],
    },
    [Permission.ROLE_READ]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG],
    },
    [Permission.ROLE_READ_PRIVATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG],
    },
    [Permission.ROLE_UPDATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG],
    },
    [Permission.ROLE_DELETE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG],
    },
    [Permission.ROLE_UPDATE_SYSTEM_ROLE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
    },
    // ── MEMBERSHIP ────────────────────────────────────────────────────────────
    [Permission.MEMBERSHIP_CREATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.CAMPUS, Scope.ORG],
    },
    [Permission.MEMBERSHIP_READ]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.SELF, Scope.CAMPUS, Scope.ORG],
    },
    [Permission.MEMBERSHIP_READ_PRIVATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.SELF, Scope.CAMPUS, Scope.ORG],
    },
    [Permission.MEMBERSHIP_UPDATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.SELF, Scope.CAMPUS, Scope.ORG],
    },
    [Permission.MEMBERSHIP_DELETE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.CAMPUS, Scope.ORG],
    },
    [Permission.MEMBERSHIP_STATUS_UPDATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.CAMPUS, Scope.ORG],
    },
    [Permission.MEMBERSHIP_PERMISSION_UPDATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.CAMPUS, Scope.ORG, Scope.SYSTEM],
    },
    // ── ACADEMIC PERIOD ───────────────────────────────────────────────────────
    [Permission.ACADEMIC_PERIOD_CREATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG],
    },
    [Permission.ACADEMIC_PERIOD_READ]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.CAMPUS, Scope.ORG],
    },
    [Permission.ACADEMIC_PERIOD_UPDATE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG],
    },
    [Permission.ACADEMIC_PERIOD_DELETE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG],
    },
    // ── FILE MODULE ───────────────────────────────────────────────────────────
    [Permission.FILE_CREATE]: {
        [PermissionCategory.USER]: [Scope.SELF, Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.CAMPUS, Scope.ORG, Scope.SYSTEM],
    },
    [Permission.FILE_READ]: {
        [PermissionCategory.USER]: [Scope.SELF, Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.CAMPUS, Scope.ORG, Scope.SYSTEM],
    },
    [Permission.FILE_UPDATE]: {
        [PermissionCategory.USER]: [Scope.SELF, Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.CAMPUS, Scope.ORG, Scope.SYSTEM],
    },
    [Permission.FILE_DELETE]: {
        [PermissionCategory.USER]: [Scope.SELF, Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.CAMPUS, Scope.ORG, Scope.SYSTEM],
    },
    [Permission.FILE_SHARE]: {
        [PermissionCategory.USER]: [Scope.SELF, Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.CAMPUS, Scope.ORG, Scope.SYSTEM],
    },
    [Permission.FILE_LINK]: {
        [PermissionCategory.USER]: [Scope.SELF, Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.CAMPUS, Scope.ORG, Scope.SYSTEM],
    },
    [Permission.FILE_QUOTA_MANAGE]: {
        [PermissionCategory.USER]: [Scope.SYSTEM],
        [PermissionCategory.MEMBERSHIP]: [Scope.ORG, Scope.SYSTEM],
    },
});
export const SPECIAL_ROLES = {
    VEDX_EMPLOYEE: 'VEDX_EMPLOYEE',
};
/**
 * Manually-defined permission sets per role.
 * Structure: { [role]: { [PermissionCategory]: { PERMISSION_NAME: Scope } } }
 */
export const RolePermissionTemplates = {
    [UserRole.SUPER_ADMIN]: {
        [PermissionCategory.USER]: {
            USER_CREATE: Scope.SYSTEM,
            USER_READ: Scope.SYSTEM,
            USER_READ_PRIVATE: Scope.SYSTEM,
            USER_UPDATE: Scope.SYSTEM,
            USER_DELETE: Scope.SYSTEM,
            USER_BLOCK: Scope.SYSTEM,
            USER_SUSPEND: Scope.SYSTEM,
            USER_ACTIVATE: Scope.SYSTEM,
            USER_RESTORE: Scope.SYSTEM,
            USER_PERMISSION_UPDATE: Scope.SYSTEM,
            ORGANIZATION_CREATE: Scope.SYSTEM,
            ORGANIZATION_READ: Scope.SYSTEM,
            ORGANIZATION_READ_PRIVATE: Scope.SYSTEM,
            ORGANIZATION_UPDATE: Scope.SYSTEM,
            ORGANIZATION_DELETE: Scope.SYSTEM,
            ORGANIZATION_VERIFY: Scope.SYSTEM,
            ORGANIZATION_SUSPEND: Scope.SYSTEM,
            ORGANIZATION_ACTIVATE: Scope.SYSTEM,
            ORGANIZATION_FEATURES_UPDATE: Scope.SYSTEM,
            ORGANIZATION_PERMISSION_UPDATE: Scope.SYSTEM,
            CAMPUS_CREATE: Scope.SYSTEM,
            CAMPUS_READ: Scope.SYSTEM,
            CAMPUS_READ_PRIVATE: Scope.SYSTEM,
            CAMPUS_UPDATE: Scope.SYSTEM,
            CAMPUS_DELETE: Scope.SYSTEM,
            ROLE_CREATE: Scope.SYSTEM,
            ROLE_READ: Scope.SYSTEM,
            ROLE_READ_PRIVATE: Scope.SYSTEM,
            ROLE_UPDATE: Scope.SYSTEM,
            ROLE_DELETE: Scope.SYSTEM,
            ROLE_UPDATE_SYSTEM_ROLE: Scope.SYSTEM,
            MEMBERSHIP_CREATE: Scope.SYSTEM,
            MEMBERSHIP_READ: Scope.SYSTEM,
            MEMBERSHIP_READ_PRIVATE: Scope.SYSTEM,
            MEMBERSHIP_UPDATE: Scope.SYSTEM,
            MEMBERSHIP_DELETE: Scope.SYSTEM,
            MEMBERSHIP_STATUS_UPDATE: Scope.SYSTEM,
            MEMBERSHIP_PERMISSION_UPDATE: Scope.SYSTEM,
            ACADEMIC_PERIOD_CREATE: Scope.SYSTEM,
            ACADEMIC_PERIOD_READ: Scope.SYSTEM,
            ACADEMIC_PERIOD_UPDATE: Scope.SYSTEM,
            ACADEMIC_PERIOD_DELETE: Scope.SYSTEM,
        },
    },
    [SPECIAL_ROLES.VEDX_EMPLOYEE]: {
        [PermissionCategory.USER]: {
            USER_READ: Scope.SYSTEM,
            USER_READ_PRIVATE: Scope.SYSTEM,
            USER_UPDATE: Scope.SYSTEM,
            ORGANIZATION_READ: Scope.SYSTEM,
            ORGANIZATION_READ_PRIVATE: Scope.SYSTEM,
            CAMPUS_READ: Scope.SYSTEM,
            CAMPUS_READ_PRIVATE: Scope.SYSTEM,
            ROLE_READ: Scope.SYSTEM,
            ROLE_READ_PRIVATE: Scope.SYSTEM,
            MEMBERSHIP_READ: Scope.SYSTEM,
            MEMBERSHIP_READ_PRIVATE: Scope.SYSTEM,
            ACADEMIC_PERIOD_READ: Scope.SYSTEM,
        },
    },
    [UserRole.VEDX_USER]: {
        [PermissionCategory.USER]: {
            USER_READ: Scope.SELF,
            USER_READ_PRIVATE: Scope.SELF,
            USER_UPDATE: Scope.SELF,
        },
    },
    [Role.ORGANIZATION_ADMIN]: {
        [PermissionCategory.MEMBERSHIP]: {
            ORGANIZATION_READ: Scope.ORG,
            ORGANIZATION_READ_PRIVATE: Scope.ORG,
            ORGANIZATION_UPDATE: Scope.ORG,
            ORGANIZATION_FEATURES_UPDATE: Scope.ORG,
            ORGANIZATION_PERMISSION_UPDATE: Scope.ORG,
            CAMPUS_CREATE: Scope.ORG,
            CAMPUS_READ: Scope.ORG,
            CAMPUS_READ_PRIVATE: Scope.ORG,
            CAMPUS_UPDATE: Scope.ORG,
            CAMPUS_DELETE: Scope.ORG,
            ROLE_CREATE: Scope.ORG,
            ROLE_READ: Scope.ORG,
            ROLE_READ_PRIVATE: Scope.ORG,
            ROLE_UPDATE: Scope.ORG,
            ROLE_DELETE: Scope.ORG,
            MEMBERSHIP_CREATE: Scope.ORG,
            MEMBERSHIP_READ: Scope.ORG,
            MEMBERSHIP_READ_PRIVATE: Scope.ORG,
            MEMBERSHIP_UPDATE: Scope.ORG,
            MEMBERSHIP_DELETE: Scope.ORG,
            MEMBERSHIP_STATUS_UPDATE: Scope.ORG,
            MEMBERSHIP_PERMISSION_UPDATE: Scope.ORG,
            ACADEMIC_PERIOD_CREATE: Scope.ORG,
            ACADEMIC_PERIOD_READ: Scope.ORG,
            ACADEMIC_PERIOD_UPDATE: Scope.ORG,
            ACADEMIC_PERIOD_DELETE: Scope.ORG,
        },
    },
    [Role.CAMPUS_ADMIN]: {
        [PermissionCategory.MEMBERSHIP]: {
            CAMPUS_READ: Scope.CAMPUS,
            CAMPUS_READ_PRIVATE: Scope.CAMPUS,
            CAMPUS_UPDATE: Scope.CAMPUS,
            MEMBERSHIP_CREATE: Scope.CAMPUS,
            MEMBERSHIP_READ: Scope.CAMPUS,
            MEMBERSHIP_READ_PRIVATE: Scope.CAMPUS,
            MEMBERSHIP_UPDATE: Scope.CAMPUS,
            MEMBERSHIP_DELETE: Scope.CAMPUS,
            MEMBERSHIP_STATUS_UPDATE: Scope.CAMPUS,
            MEMBERSHIP_PERMISSION_UPDATE: Scope.CAMPUS,
            ACADEMIC_PERIOD_READ: Scope.CAMPUS,
        },
    },
    [Role.PRINCIPAL]: {
        [PermissionCategory.MEMBERSHIP]: {
            CAMPUS_READ: Scope.CAMPUS,
            CAMPUS_READ_PRIVATE: Scope.CAMPUS,
            CAMPUS_UPDATE: Scope.CAMPUS,
            MEMBERSHIP_CREATE: Scope.CAMPUS,
            MEMBERSHIP_READ: Scope.CAMPUS,
            MEMBERSHIP_READ_PRIVATE: Scope.CAMPUS,
            MEMBERSHIP_UPDATE: Scope.CAMPUS,
            MEMBERSHIP_DELETE: Scope.CAMPUS,
            MEMBERSHIP_STATUS_UPDATE: Scope.CAMPUS,
            MEMBERSHIP_PERMISSION_UPDATE: Scope.CAMPUS,
            ACADEMIC_PERIOD_READ: Scope.CAMPUS,
        },
    },
    [Role.TEACHER]: {
        [PermissionCategory.MEMBERSHIP]: {
            CAMPUS_READ: Scope.CAMPUS,
            MEMBERSHIP_READ: Scope.CAMPUS,
            MEMBERSHIP_READ_PRIVATE: Scope.SELF,
            MEMBERSHIP_UPDATE: Scope.SELF,
            ACADEMIC_PERIOD_READ: Scope.CAMPUS,
        },
    },
    [Role.DRIVER]: {
        [PermissionCategory.MEMBERSHIP]: {
            CAMPUS_READ: Scope.CAMPUS,
            MEMBERSHIP_READ: Scope.SELF,
            MEMBERSHIP_READ_PRIVATE: Scope.SELF,
            MEMBERSHIP_UPDATE: Scope.SELF,
            ACADEMIC_PERIOD_READ: Scope.CAMPUS,
        },
    },
    [Role.ACCOUNTANT]: {
        [PermissionCategory.MEMBERSHIP]: {
            CAMPUS_READ: Scope.CAMPUS,
            MEMBERSHIP_READ: Scope.CAMPUS,
            MEMBERSHIP_READ_PRIVATE: Scope.CAMPUS,
            MEMBERSHIP_UPDATE: Scope.SELF,
            ACADEMIC_PERIOD_READ: Scope.CAMPUS,
        },
    },
    [Role.LIBRARIAN]: {
        [PermissionCategory.MEMBERSHIP]: {
            CAMPUS_READ: Scope.CAMPUS,
            MEMBERSHIP_READ: Scope.CAMPUS,
            MEMBERSHIP_READ_PRIVATE: Scope.SELF,
            MEMBERSHIP_UPDATE: Scope.SELF,
            ACADEMIC_PERIOD_READ: Scope.CAMPUS,
        },
    },
    [Role.STAFF]: {
        [PermissionCategory.MEMBERSHIP]: {
            CAMPUS_READ: Scope.CAMPUS,
            MEMBERSHIP_READ: Scope.SELF,
            MEMBERSHIP_READ_PRIVATE: Scope.SELF,
            MEMBERSHIP_UPDATE: Scope.SELF,
            ACADEMIC_PERIOD_READ: Scope.CAMPUS,
        },
    },
    [Role.STUDENT]: {
        [PermissionCategory.MEMBERSHIP]: {
            CAMPUS_READ: Scope.CAMPUS,
            MEMBERSHIP_READ: Scope.SELF,
            MEMBERSHIP_READ_PRIVATE: Scope.SELF,
            MEMBERSHIP_UPDATE: Scope.SELF,
            ACADEMIC_PERIOD_READ: Scope.CAMPUS,
        },
    },
};
/** Event names emitted after permission mutations */
export const PERMISSION_EVENTS = Object.freeze({
    GLOBAL_CHANGED: 'permission:global:changed',
    ORGANIZATION_GRANT_CHANGED: 'permission:organizationGrant:changed',
    MEMBERSHIP_CHANGED: 'permission:membership:changed',
    MEMBERSHIP_ADDED: 'permission:membership:added',
    MEMBERSHIP_REMOVED: 'permission:membership:removed',
});
/** Module constants and cache configuration */
export const PERMISSION_CONSTANTS = {
    CACHE_NAMESPACE: 'permission',
    CACHE_TTL_SECONDS: 3600,
    USER_CACHE_NAMESPACE: 'permission:user',
    USER_CACHE_TTL_SECONDS: 3600, // Safety TTL (1 hour) with proactive invalidation on update
    MAX_RETRY_ATTEMPTS: 5,
};
