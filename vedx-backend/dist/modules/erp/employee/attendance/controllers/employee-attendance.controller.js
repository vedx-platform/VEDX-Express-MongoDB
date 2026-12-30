import * as attendanceService from '../services/employee-attendance.service.js';
import asyncHandlerUtil from '../../../../../shared/utils/async-handler.util.js';
import { STATUS_CODES } from '../../../../../shared/constants/status-codes.js';
import { successResponse } from '../../../../../shared/utils/response.util.js';
/* =========================================================
   GET ALL EMPLOYEE ATTENDANCES
========================================================= */
export const getAllEmployeeAttendances = asyncHandlerUtil(async (req, res) => {
    const result = await attendanceService.getAllEmployeeAttendances(String(req.auth.organizationId), req.query);
    successResponse(res, result, 'Employee attendances fetched successfully', STATUS_CODES.OK);
});
/* =========================================================
   GET EMPLOYEE ATTENDANCE BY ID
========================================================= */
export const getEmployeeAttendanceById = asyncHandlerUtil(async (req, res) => {
    const result = await attendanceService.getEmployeeAttendanceById(String(req.auth.organizationId), String(req.params.id));
    successResponse(res, result, 'Employee attendance fetched successfully', STATUS_CODES.OK);
});
/* =========================================================
   CREATE EMPLOYEE ATTENDANCE
========================================================= */
export const createEmployeeAttendance = asyncHandlerUtil(async (req, res) => {
    const result = await attendanceService.createEmployeeAttendance({
        ...req.body,
        organizationId: String(req.auth.organizationId),
        markedBy: req.auth.membershipId,
    });
    successResponse(res, result, 'Employee attendance created successfully', STATUS_CODES.CREATED);
});
/* =========================================================
   UPDATE EMPLOYEE ATTENDANCE
========================================================= */
export const updateEmployeeAttendance = asyncHandlerUtil(async (req, res) => {
    const result = await attendanceService.updateEmployeeAttendance(String(req.auth.organizationId), String(req.params.id), req.body);
    successResponse(res, result, 'Employee attendance updated successfully', STATUS_CODES.OK);
});
/* =========================================================
   DELETE EMPLOYEE ATTENDANCE
========================================================= */
export const deleteEmployeeAttendance = asyncHandlerUtil(async (req, res) => {
    await attendanceService.deleteEmployeeAttendance(String(req.auth.organizationId), String(req.params.id));
    successResponse(res, null, 'Employee attendance deleted successfully', STATUS_CODES.OK);
});
