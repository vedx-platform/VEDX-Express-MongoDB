import express from 'express';
import { getStudentDate, getStudentMonth, getStudentYear, getStudentMonthlyAttendanceCtrl, getAcademicUnitDate, getAcademicUnitYear, getOrganizationDate, getOrganizationYear, } from '../controllers/attendance-read.controller.js';
const router = express.Router();
/* ================= STUDENT ================= */
router.get('/student/:studentId/date/:date', getStudentDate);
router.get('/student/:studentId/month/:academicYearId/:month', getStudentMonth);
router.get('/student/:studentId/year/:academicYearId', getStudentYear);
/* ================= STUDENT MONTHLY (DATE + STATUS) ================= */
router.get('/student/:studentId/monthly', getStudentMonthlyAttendanceCtrl);
/* ================= ACADEMIC UNIT ================= */
router.get('/academic-unit/:academicUnitId/date/:date', getAcademicUnitDate);
router.get('/academic-unit/:academicUnitId/year/:academicYearId', getAcademicUnitYear);
/* ================= ORGANIZATION ================= */
router.get('/organization/date/:date', getOrganizationDate);
router.get('/organization/year/:academicYearId', getOrganizationYear);
export default router;
