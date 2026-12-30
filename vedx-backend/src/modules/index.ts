import { Router } from 'express';
import { authRoutes } from './core/identity/auth/index.js';
import { otpRoutes } from './core/identity/otp/index.js';
import { userRoutes } from './core/identity/user/index.js';
import { sessionRoutes } from './core/identity/session/index.js';
import { organizationRoutes } from './core/tenant/organization/index.js';
import { membershipRoutes } from './core/tenant/membership/index.js';
import { roleRoutes } from './core/tenant/role/index.js';
import { campusRoutes } from './core/tenant/campus/index.js';
import { permissionRoutes } from './core/identity/permission/index.js';
import { fileRoutes } from './core/platform/file/index.js';
import { periodRoutes } from './erp/academic/period/index.js';

const router = Router();

router.use('/auth', authRoutes);
router.use('/otp', otpRoutes);
router.use('/users', userRoutes);
router.use('/sessions', sessionRoutes);
router.use('/organizations', organizationRoutes);
router.use('/campuses', campusRoutes);
router.use('/memberships', membershipRoutes);
router.use('/roles', roleRoutes);
router.use('/permissions', permissionRoutes);
router.use('/files', fileRoutes);
router.use('/academic-periods', periodRoutes);

export default router;
