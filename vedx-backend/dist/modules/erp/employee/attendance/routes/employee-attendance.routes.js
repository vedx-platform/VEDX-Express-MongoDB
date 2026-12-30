// src/attendance/employeeAttendance/employeeAttendance.routes.ts
import express from 'express';
import * as attendanceController from '../controllers/employee-attendance.controller.js';
const router = express.Router();
/* =========================================================
   EMPLOYEE ATTENDANCES ROUTES
========================================================= */
router.get('/', attendanceController.getAllEmployeeAttendances);
router.get('/:id', attendanceController.getEmployeeAttendanceById);
router.post('/', attendanceController.createEmployeeAttendance);
router.put('/:id', attendanceController.updateEmployeeAttendance);
router.delete('/:id', attendanceController.deleteEmployeeAttendance);
export default router;
