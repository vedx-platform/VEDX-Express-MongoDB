import { Router } from 'express';
import { OrganizationController } from './organization.controller.js';
import { authenticate } from '../../../../shared/middleware/auth.middleware.js';
import { authorize, Permission } from '../../identity/permission/index.js';
import {
  validateBody,
  validateQuery,
  validateParams,
} from '../../../../shared/middleware/validate.middleware.js';
import {
  listMiniSchema,
  listSchema,
  createSchema,
  updateSchema,
  verifySchema,
  getByIdSchema,
} from './organization.schema.js';

const router = Router();

router.use(authenticate);

router.get('/mini', validateQuery(listMiniSchema), OrganizationController.listMini);

router.get('/mini/:id', validateParams(getByIdSchema), OrganizationController.getMiniById);

router.get('/', validateQuery(listSchema), OrganizationController.list);

router.post(
  '/',
  authorize(Permission.ORGANIZATION_CREATE),
  validateBody(createSchema),
  OrganizationController.create,
);

router.get(
  '/:id',
  authorize(Permission.ORGANIZATION_READ),
  validateParams(getByIdSchema),
  OrganizationController.getById,
);

router.patch(
  '/:id',
  authorize(Permission.ORGANIZATION_UPDATE),
  validateParams(getByIdSchema),
  validateBody(updateSchema),
  OrganizationController.update,
);

router.post(
  '/:id/verify',
  authorize(Permission.ORGANIZATION_VERIFY),
  validateParams(getByIdSchema),
  validateBody(verifySchema),
  OrganizationController.verify,
);

router.post(
  '/:id/suspend',
  authorize(Permission.ORGANIZATION_SUSPEND),
  validateParams(getByIdSchema),
  OrganizationController.suspend,
);

router.post(
  '/:id/activate',
  authorize(Permission.ORGANIZATION_ACTIVATE),
  validateParams(getByIdSchema),
  OrganizationController.activate,
);

router.delete(
  '/:id',
  authorize(Permission.ORGANIZATION_DELETE),
  validateParams(getByIdSchema),
  OrganizationController.deleteOrganization,
);

export const organizationRoutes = router;
