// ── Public API ───────────────────────────────────────────────────────────────
export { PermissionService } from './permission.service.js';
export { authorize } from './permission.middleware.js';
export { permissionRoutes } from './permission.routes.js';
export { permissionEmitter } from './permission.events.js';

// ── Bitmask Engine (external consumers) ─────────────────────────────────────
export { serializeGrants, computeEffective, hasPermission } from './permission.engine.js';

// ── Constants & Enums ────────────────────────────────────────────────────────
export {
  Permission,
  Scope,
  PERMISSION_CONSTANTS,
  PERMISSION_EVENTS,
  SPECIAL_ROLES,
  RolePermissionTemplates,
} from './permission.constants.js';

// ── Access Guards ────────────────────────────────────────────────────────────
export { checkAccess, guardQuery } from './permission.guard.js';

// ── Types & DTOs ─────────────────────────────────────────────────────────────
export type {
  ResolveResult,
  ComputeEffectiveOpts,
  PermissionContext,
  CheckAccessContext,
  AuthorizeOptions,
} from './permission.types.js';
export type {
  PermissionCheckDto,
  UserPermissionsResponseDto,
  GlobalPermissionsResponseDto,
  OrganizationPermissionsResponseDto,
  MembershipPermissionsResponseDto,
} from './permission.dto.js';

// ── Cache ────────────────────────────────────────────────────────────────────
export { PermissionCache } from './permission.cache.js';
