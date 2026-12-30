import { MAX_PERMISSION_INDEX, PermissionScopes, Scope, } from './permission.constants.js';
import { toBig } from './permission.engine.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
/**
 * Checks if a target mask is in a valid format (numeric string, number, or bigint).
 */
export const isValidMaskFormat = (v) => {
    if (typeof v === 'bigint')
        return true;
    if (typeof v === 'number')
        return Number.isFinite(v) && !Number.isNaN(v);
    if (typeof v === 'string')
        return /^\d+$/.test(v.trim());
    return false;
};
/**
 * Checks whether req.permission's scope covers the given resource document.
 * Called in controllers AFTER authorize() has already passed.
 */
export const checkAccess = (req, resource) => {
    if (!req.permission?.allowed || !req.auth || !resource)
        return false;
    const { scope, grantedFor } = req.permission;
    const { userId, membershipId, organizationId, campusId } = req.auth;
    const eq = (a, b) => a !== null && a !== undefined && b !== null && b !== undefined && String(a) === String(b);
    const resourceId = resource.id;
    switch (scope) {
        case Scope.SELF:
            return eq(resource.userId, userId) || eq(resourceId, userId) || eq(resourceId, membershipId);
        case Scope.CAMPUS:
            return eq(resource.campusId ?? resourceId, campusId);
        case Scope.ORGANIZATION:
        case Scope.ORG:
            // Standard path: session is active inside this organization
            if (eq(resource.organizationId ?? resourceId, organizationId))
                return true;
            // Cross-organization path: user has an explicit organization grant for a different organization
            if (grantedFor) {
                return eq(resource.organizationId ?? resourceId, grantedFor);
            }
            return false;
        case Scope.SYSTEM:
            return true;
        default:
            return false;
    }
};
/**
 * Merges a scope-based filter into an existing query object.
 * Restricts query results according to actor's permission scope.
 */
export const guardQuery = (req, baseQuery = {}, modelName = '') => {
    if (!req.permission || !req.auth)
        return baseQuery;
    const { scope } = req.permission;
    const { userId, membershipId, organizationId, campusId } = req.auth;
    let scopeFilter = {};
    switch (scope) {
        case Scope.SELF:
            if (!userId)
                return { id: null };
            if (modelName === 'User') {
                scopeFilter = { id: userId };
            }
            else if (modelName === 'Membership') {
                scopeFilter = membershipId ? { id: membershipId } : { userId };
            }
            else {
                scopeFilter = { userId };
            }
            break;
        case Scope.CAMPUS:
            if (!campusId)
                return { id: null };
            scopeFilter = modelName === 'Campus' ? { id: campusId } : { campusId };
            break;
        case Scope.ORG:
            if (!organizationId)
                return { id: null };
            scopeFilter = modelName === 'Organization' ? { id: organizationId } : { organizationId };
            break;
        case Scope.SYSTEM:
            return baseQuery; // no restriction
        default:
            return { id: null }; // deny all
    }
    if (!baseQuery || Object.keys(baseQuery).length === 0)
        return scopeFilter;
    return { ...baseQuery, ...scopeFilter };
};
/**
 * Validates that a target permission mask is within the bounds the caller
 * is allowed to grant.
 *
 * Checks for each set bit in targetMask:
 *   1. The target scope must be listed in PermissionScopes for that category.
 *   2. The caller must hold that permission.
 *   3. The target scope must not exceed the caller's own scope (no escalation).
 *
 * SUPER_ADMIN bypasses checks 1–3.
 */
export const validatePermissionScope = (targetMask, callerMask, callerIsAdmin = false, targetCategory = null) => {
    if (!isValidMaskFormat(targetMask)) {
        throw new AppError('Permissions mask must be a valid numeric string, number, or bigint', STATUS_CODES.BAD_REQUEST);
    }
    const target = toBig(targetMask);
    const caller = toBig(callerMask);
    let errorPermissionsMask = 0n;
    let errorCount = 0;
    let validCount = 0;
    for (let i = 0; i <= MAX_PERMISSION_INDEX; i++) {
        const shift = BigInt(i) * 3n;
        const targetBits = (target >> shift) & 7n;
        if (targetBits === 0n)
            continue;
        // Enforce structure check: non-zero slot must have allow bit (bit 0) set to 1
        if ((targetBits & 1n) === 0n) {
            errorCount++;
            errorPermissionsMask |= targetBits << shift;
            continue;
        }
        // Admin bypass
        if (callerIsAdmin) {
            validCount++;
            continue;
        }
        const targetScope = targetBits >> 1n;
        const scopesMap = PermissionScopes[i];
        let allowed = [];
        if (scopesMap) {
            if (targetCategory && targetCategory in scopesMap) {
                const categoryScopes = scopesMap[targetCategory];
                allowed = categoryScopes ?? [];
            }
            else {
                // Collect all scopes across categories for this permission
                allowed = Object.values(scopesMap).flat();
            }
        }
        // Check 1: scope is valid for this category
        if (!allowed.includes(targetScope)) {
            errorCount++;
            errorPermissionsMask |= targetBits << shift;
            continue;
        }
        const callerBits = (caller >> shift) & 7n;
        const callerScope = callerBits >> 1n;
        // Check 2: caller holds this permission at all (allow bit 0 is set)
        if ((callerBits & 1n) === 0n) {
            errorCount++;
            errorPermissionsMask |= targetBits << shift;
            continue;
        }
        // Check 3: no scope escalation
        if (targetScope > callerScope) {
            errorCount++;
            errorPermissionsMask |= targetBits << shift;
            continue;
        }
        validCount++;
    }
    return {
        valid: errorCount === 0,
        validCount: errorCount === 0 ? validCount : 0,
        errorCount,
        errorPermissionsMask: errorPermissionsMask.toString(),
    };
};
/**
 * Enforces that all set bits in targetMask have a scope supported for the targetCategory.
 * Throws an AppError if any violation is detected.
 */
export const validateMaskStructure = (targetMask, targetCategory) => {
    if (!isValidMaskFormat(targetMask)) {
        throw new AppError('Permissions mask must be a valid numeric string, number, or bigint', STATUS_CODES.BAD_REQUEST);
    }
    const target = toBig(targetMask);
    for (let i = 0; i <= MAX_PERMISSION_INDEX; i++) {
        const shift = BigInt(i) * 3n;
        const targetBits = (target >> shift) & 7n;
        if (targetBits === 0n)
            continue;
        if ((targetBits & 1n) === 0n) {
            throw new AppError(`Invalid permission configuration: permission at index ${i} must have its allow bit set`, STATUS_CODES.BAD_REQUEST);
        }
        const targetScope = targetBits >> 1n;
        const scopesMap = PermissionScopes[i];
        const allowed = scopesMap?.[targetCategory] ?? [];
        if (!allowed.includes(targetScope)) {
            throw new AppError(`Invalid permission configuration: permission at index ${i} has an invalid or unsupported scope ${targetScope} for category ${targetCategory}`, STATUS_CODES.BAD_REQUEST);
        }
    }
};
