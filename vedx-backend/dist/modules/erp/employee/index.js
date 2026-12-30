import { Router } from 'express';
import attendance from './attendance/index.js';
const router = Router();
router.use('/attendance', attendance);
export default router;
