import { Request, Response, NextFunction, RequestHandler } from 'express';
import { AuthenticatedRequest } from '../../../../shared/types/express.js';
import { resolve } from './permission.engine.js';
import { Scope } from './permission.constants.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import type { AuthorizeOptions } from './permission.types.js';

/**
 * Route permission guard middleware.
 *
 * Resolution order:
 *   1. isAdmin (System Admin) → immediate pass (scope = SYSTEM)
 *   2. permissions → encodes global + membership + current-org grant (precomputed)
 *   3. cross-org fallback → organizationPermissions[organizationId] (if organizationParam declared or inferred)
 *   4. deny → 403 Forbidden
 *
 * Sets req.permission = { allowed, scope, bit, grantedFor? }
 */
export const authorize =
  (bit: number, { organizationParam = null }: AuthorizeOptions = {}): RequestHandler =>
  (req: Request, _res: Response, next: NextFunction) => {
    const authReq = req as AuthenticatedRequest;
    if (!authReq.auth) {
      return next(new AppError('Authentication context missing', STATUS_CODES.UNAUTHORIZED));
    }
    const { permissions, isAdmin, organizationPermissions } = authReq.auth;

    // Step 1: Admin bypass
    if (isAdmin) {
      authReq.permission = { allowed: true, scope: Scope.SYSTEM, bit };
      return next();
    }

    // Step 2: Resolve from session permissions
    const { allowed, scope } = resolve(permissions ?? '0', bit);
    if (allowed) {
      authReq.permission = { allowed, scope, bit };
      return next();
    }

    // Step 3: Cross-organization grant — check organizationPermissions snapshot synchronously
    const targetOrganizationId = organizationParam
      ? (req.params?.[organizationParam] ??
        req.body?.[organizationParam] ??
        req.query?.[organizationParam])
      : (req.params?.organizationId ??
        req.body?.organizationId ??
        req.query?.organizationId ??
        (req.baseUrl?.includes('organizations') ? req.params?.id : null));

    if (targetOrganizationId) {
      const organizationIdStr =
        typeof targetOrganizationId === 'string'
          ? targetOrganizationId
          : Array.isArray(targetOrganizationId)
            ? targetOrganizationId[0]
            : String(targetOrganizationId);

      if (organizationIdStr) {
        const organizationMask = organizationPermissions?.[organizationIdStr] ?? '0';
        const { allowed: organizationAllowed, scope: organizationScope } = resolve(
          organizationMask,
          bit,
        );
        if (organizationAllowed) {
          authReq.permission = {
            allowed: organizationAllowed,
            scope: organizationScope,
            bit,
            grantedFor: organizationIdStr,
          };
          return next();
        }
      }
    }

    // Step 4: Deny
    return next(new AppError('Permission denied', STATUS_CODES.FORBIDDEN));
  };

export default authorize;
