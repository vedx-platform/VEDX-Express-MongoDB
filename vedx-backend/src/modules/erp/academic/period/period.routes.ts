import { Router } from 'express';
import { PeriodController } from './period.controller.js';
import { authenticate } from '../../../../shared/middleware/auth.middleware.js';
import {
  validateBody,
  validateParams,
  validateQuery,
} from '../../../../shared/middleware/validate.middleware.js';
import {
  createPeriodSchema,
  updatePeriodSchema,
  periodIdParamSchema,
  listPeriodSchema,
} from './period.schema.js';

const router = Router();

router.use(authenticate);

router.get('/', validateQuery(listPeriodSchema), PeriodController.list);
router.post('/', validateBody(createPeriodSchema), PeriodController.create);
router.get('/organization/:organizationId', PeriodController.getByOrganizationId);
router.get('/:id', validateParams(periodIdParamSchema), PeriodController.getById);
router.put(
  '/:id',
  validateParams(periodIdParamSchema),
  validateBody(updatePeriodSchema),
  PeriodController.update,
);
router.delete('/:id', validateParams(periodIdParamSchema), PeriodController.delete);

export const periodRoutes = router;
