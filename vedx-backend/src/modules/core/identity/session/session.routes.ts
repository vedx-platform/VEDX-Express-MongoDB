import { Router } from 'express';
import { SessionController } from './session.controller.js';
import { authenticate } from '../../../../shared/middleware/auth.middleware.js';
import { validateParams } from '../../../../shared/middleware/validate.middleware.js';
import { sessionIdParamSchema } from './session.schema.js';

const router = Router();

// All session management routes require authentication
router.use(authenticate);

router.post('/logout', SessionController.logout);
router.post('/logout/all', SessionController.logoutAll);
router.get('/', SessionController.getActiveSessions);
router.get('/all', SessionController.getUserSessions);
router.post('/revoke-all', SessionController.revokeAll);
router.get('/:id', validateParams(sessionIdParamSchema), SessionController.getById);
router.post('/:id/revoke', validateParams(sessionIdParamSchema), SessionController.revokeSession);
router.delete('/:sessionId', validateParams(sessionIdParamSchema), SessionController.revokeSession);

export const sessionRoutes = router;
