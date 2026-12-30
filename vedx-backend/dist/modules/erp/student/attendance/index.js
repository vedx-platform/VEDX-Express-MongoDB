import { Router } from 'express';
import studentAttendanceRoutes from './routes/student-attendance.routes.js';
import attendanceReadRoutes from './routes/attendance-read.routes.js';
const router = Router();
router.use(studentAttendanceRoutes);
router.use(attendanceReadRoutes);
export default router;
