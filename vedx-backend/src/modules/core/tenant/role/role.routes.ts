import { Router } from 'express';
import { RoleController } from './role.controller.js';
import { authenticate } from '../../../../shared/middleware/auth.middleware.js';
import { authorize, Permission } from '../../identity/permission/index.js';
import {
  validateBody,
  validateParams,
  validateQuery,
} from '../../../../shared/middleware/validate.middleware.js';
import {
  listSchema,
  listMiniSchema,
  createSchema,
  updateSchema,
  getByIdSchema,
  deleteSchema,
} from './role.schema.js';

const router = Router({ mergeParams: true });

router.use(authenticate);

// Mini routes
router.get(
  '/mini',
  authorize(Permission.ROLE_READ),
  validateQuery(listMiniSchema),
  RoleController.listMini,
);

router.get(
  '/mini/:id',
  authorize(Permission.ROLE_READ),
  validateParams(getByIdSchema),
  RoleController.getMiniById,
);

// Standard CRUD
router.get('/', authorize(Permission.ROLE_READ), validateQuery(listSchema), RoleController.list);

router.post(
  '/',
  authorize(Permission.ROLE_CREATE),
  validateBody(createSchema),
  RoleController.create,
);

router.get(
  '/:id',
  authorize(Permission.ROLE_READ),
  validateParams(getByIdSchema),
  RoleController.getById,
);

router.patch(
  '/:id',
  authorize(Permission.ROLE_UPDATE),
  validateParams(getByIdSchema),
  validateBody(updateSchema),
  RoleController.update,
);

router.delete(
  '/:id',
  authorize(Permission.ROLE_DELETE),
  validateParams(getByIdSchema),
  validateBody(deleteSchema),
  RoleController.deleteRole,
);

export const roleRoutes = router;
