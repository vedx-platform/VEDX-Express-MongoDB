import { Router } from 'express';
import employeeAttendanceRoutes from './routes/employee-attendance.routes.js';
const router = Router();
router.use(employeeAttendanceRoutes);
export default router;
