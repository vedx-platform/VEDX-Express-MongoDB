import { Router } from 'express';
import { CampusController } from './campus.controller.js';
import { authenticate } from '../../../../shared/middleware/auth.middleware.js';
import { authorize, Permission } from '../../identity/permission/index.js';
import {
  validateQuery,
  validateBody,
  validateParams,
} from '../../../../shared/middleware/validate.middleware.js';
import {
  listMiniSchema,
  listSchema,
  createSchema,
  updateSchema,
  updateScheduleSchema,
  deleteSchema,
  getByIdSchema,
} from './campus.schema.js';

const router = Router({ mergeParams: true });

router.use(authenticate);

router.get(
  '/mini',
  authorize(Permission.CAMPUS_READ),
  validateQuery(listMiniSchema),
  CampusController.listMini,
);

router.get(
  '/mini/:id',
  authorize(Permission.CAMPUS_READ),
  validateParams(getByIdSchema),
  CampusController.getMiniById,
);

router.get(
  '/',
  authorize(Permission.CAMPUS_READ),
  validateQuery(listSchema),
  CampusController.list,
);

router.post(
  '/',
  authorize(Permission.CAMPUS_CREATE),
  validateBody(createSchema),
  CampusController.create,
);

router.get(
  '/:id',
  authorize(Permission.CAMPUS_READ),
  validateParams(getByIdSchema),
  CampusController.getById,
);

router.get(
  '/:id/status',
  authorize(Permission.CAMPUS_READ),
  validateParams(getByIdSchema),
  CampusController.getStatus,
);

router.patch(
  '/:id',
  authorize(Permission.CAMPUS_UPDATE),
  validateParams(getByIdSchema),
  validateBody(updateSchema),
  CampusController.update,
);

router.patch(
  '/:id/schedule',
  authorize(Permission.CAMPUS_UPDATE),
  validateParams(getByIdSchema),
  validateBody(updateScheduleSchema),
  CampusController.updateSchedule,
);

router.post(
  '/:id/set-primary',
  authorize(Permission.CAMPUS_UPDATE),
  validateParams(getByIdSchema),
  CampusController.setPrimaryCampus,
);

router.delete(
  '/:id',
  authorize(Permission.CAMPUS_DELETE),
  validateParams(getByIdSchema),
  validateBody(deleteSchema),
  CampusController.deleteCampus,
);

export const campusRoutes = router;
