import {
  MAX_PERMISSION_INDEX,
  Permission,
  PermissionCategory,
  PERMISSION_CONFIG,
  PermissionScopes,
  RolePermissionTemplates,
  Scope,
  SPECIAL_ROLES,
} from './permission.constants.js';
import { UserRole } from '../user/index.js';
import { Role } from '../../tenant/role/index.js';
import type { ComputeEffectiveOpts, ResolveResult } from './permission.types.js';

const BITS = PERMISSION_CONFIG.SLOT_BITS;
const MASK = PERMISSION_CONFIG.SLOT_MASK;

/**
 * Coerce any mask value to BigInt safely without throwing.
 */
export const toBig = (v: unknown): bigint => {
  if (typeof v === 'bigint') return v;
  if (typeof v === 'number') {
    if (Number.isNaN(v) || !Number.isFinite(v)) return 0n;
    return BigInt(Math.trunc(v));
  }
  if (typeof v === 'string') {
    const trimmed = v.trim();
    if (!trimmed || !/^-?\d+$/.test(trimmed)) return 0n;
    try {
      return BigInt(trimmed);
    } catch {
      return 0n;
    }
  }
  return 0n;
};

/**
 * Extract the raw 3-bit slot for permission at index i.
 */
export const slot = (mask: unknown, i: number): bigint =>
  (toBig(mask) >> (BigInt(i) * BITS)) & MASK;

// ─── READ ────────────────────────────────────────────────────────────────────

/**
 * Returns { allowed: boolean, scope: BigInt } for permission bit i.
 * Primary function called by authorize() at request time.
 */
export const resolve = (mask: unknown, i: number): ResolveResult => {
  const b = slot(mask, i);
  return { allowed: (b & 1n) === 1n, scope: b >> 1n };
};

export const hasPermission = (mask: unknown, i: number): boolean => (slot(mask, i) & 1n) === 1n;

export const getScope = (mask: unknown, i: number): bigint => slot(mask, i) >> 1n;

// ─── WRITE ───────────────────────────────────────────────────────────────────

/**
 * Grant permission at index i with the given scope.
 * @param mask existing mask
 * @param i permission index
 * @param scope Scope.SELF | CAMPUS | ORG | SYSTEM
 * @returns updated mask as decimal string
 */
export const grant = (mask: unknown, i: number, scope: bigint): string => {
  const s = BigInt(i) * BITS;
  const bits = (BigInt(scope) << 1n) | 1n;
  return ((toBig(mask) & ~(MASK << s)) | (bits << s)).toString();
};

/**
 * Revoke permission at index i (zero out its slot).
 */
export const revoke = (mask: unknown, i: number): string =>
  (toBig(mask) & ~(MASK << (BigInt(i) * BITS))).toString();

// ─── COMBINE ─────────────────────────────────────────────────────────────────

/**
 * Merges any number of masks.
 * For each permission slot: the mask with the higher scope wins.
 * A zero slot defers to any non-zero slot from another mask.
 */
export const combineAll = (...masks: unknown[]): string => {
  const MAX = BigInt(MAX_PERMISSION_INDEX);
  let result = 0n;

  const bigMasks = masks.map(toBig);

  for (let i = 0n; i <= MAX; i++) {
    let winner = 0n;
    const shift = i * BITS;
    for (const m of bigMasks) {
      const b = (m >> shift) & MASK;
      if (b === 0n) continue;
      if (winner === 0n || b >> 1n > winner >> 1n) winner = b;
    }
    result |= winner << shift;
  }

  return result.toString();
};

/**
 * Compute the effective permission mask (session.perm) for one membership.
 *
 * Authority layers combined (higher scope wins per bit):
 *   Layer 2 — global user permissions (always present as base)
 *   Layer 3 — organization grant for current organization (if exists)
 *   Layer 4 — membership standalone permissions
 */
export const computeEffective = ({
  global,
  organizationPermissions,
  membershipPermissions,
  organizationId,
}: ComputeEffectiveOpts): string => {
  const organizationGrant = (() => {
    if (!organizationId) return '0';
    const key = organizationId.toString();
    if (organizationPermissions instanceof Map) {
      return organizationPermissions.get(key) ?? '0';
    }
    if (organizationPermissions && typeof organizationPermissions === 'object') {
      return organizationPermissions[key] ?? '0';
    }
    return '0';
  })();

  return combineAll(global ?? '0', membershipPermissions ?? '0', organizationGrant);
};

/**
 * Serialise organization permissions (Map or object) → plain JSON-safe object.
 * Used before writing organizationPermissions into a session (Redis cannot store Map).
 */
export const serializeGrants = (
  organizationsMap: Record<string, string> | Map<string, string> | null | undefined,
): Record<string, string> => {
  if (!organizationsMap) return {};
  if (organizationsMap instanceof Map) return Object.fromEntries(organizationsMap);
  return { ...organizationsMap };
};

/**
 * Builds a bitmask string from a role template for a given category context.
 * Falls back to dynamic scope-based generation if no explicit template entry exists.
 */
export const buildTemplateMask = (
  role: string,
  targetCategory: PermissionCategory = PermissionCategory.MEMBERSHIP,
): string => {
  let mask = 0n;

  const template = RolePermissionTemplates[role]?.[targetCategory];
  if (template) {
    const permMap = Permission as Record<string, number>;
    for (const [permName, assignedScope] of Object.entries(template)) {
      const permValue = permMap[permName];
      if (permValue === undefined) continue;
      const bits = (BigInt(assignedScope) << 1n) | 1n;
      mask |= bits << (BigInt(permValue) * BITS);
    }
    return mask.toString();
  }

  // Dynamic fallback: determine max scope for this role, then assign highest allowed ≤ maxScope
  let maxScope: bigint = Scope.SELF;
  if (role === UserRole.SUPER_ADMIN || role === SPECIAL_ROLES.VEDX_EMPLOYEE) {
    maxScope = Scope.SYSTEM;
  } else if (role === Role.ORGANIZATION_ADMIN) {
    maxScope = Scope.ORG;
  } else if (role === Role.CAMPUS_ADMIN || role === Role.PRINCIPAL) {
    maxScope = Scope.CAMPUS;
  }

  for (const [, permValue] of Object.entries(Permission)) {
    const scopesMap = PermissionScopes[permValue];
    if (!scopesMap) continue;

    const supported: readonly Scope[] = scopesMap[targetCategory] ?? [];
    if (supported.length === 0) continue;

    let scopeToAssign: bigint | null = null;
    if (role === UserRole.SUPER_ADMIN) {
      scopeToAssign = supported.reduce((max, s) => (s > max ? s : max), -1n);
    } else {
      const eligible = supported.filter((s) => s <= maxScope);
      scopeToAssign =
        eligible.length > 0 ? eligible.reduce((max, s) => (s > max ? s : max), -1n) : null;
    }

    if (scopeToAssign !== null && scopeToAssign !== -1n) {
      const bits = (BigInt(scopeToAssign) << 1n) | 1n;
      mask |= bits << (BigInt(permValue) * BITS);
    }
  }

  return mask.toString();
};
