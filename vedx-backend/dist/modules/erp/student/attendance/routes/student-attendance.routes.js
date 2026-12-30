import express from 'express';
import { markAcademicUnit, markStudent } from '../controllers/student-attendance.controller.js';
const router = express.Router();
/* ================= STUDENT ================= */
router.post('/student/mark', markStudent);
/* ================= ACADEMIC UNIT ================= */
router.post('/academic-unit/mark', markAcademicUnit);
export default router;
