// src/attendance/employeeAttendance/employeeAttendance.service.ts
import { EmployeeAttendance } from '../models/employee-attendance.model.js';
import { AppError } from '../../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../../shared/constants/status-codes.js';
/* =========================================================
   CREATE EMPLOYEE ATTENDANCE
========================================================= */
export const createEmployeeAttendance = async (data) => {
    const attendance = await EmployeeAttendance.create(data);
    return attendance;
};
/* =========================================================
   GET ALL ATTENDANCES
========================================================= */
export const getAllEmployeeAttendances = async (organizationId, options = {}) => {
    // Stub: implement pagination as needed
};
/* =========================================================
   GET ATTENDANCE BY ID
========================================================= */
export const getEmployeeAttendanceById = async (organizationId, id) => {
    const attendance = await EmployeeAttendance.findOne({ _id: id, organizationId })
        .populate('markedBy', 'name email')
        .populate('employees.employeeId', 'name email');
    if (!attendance)
        throw new AppError('Employee attendance not found', STATUS_CODES.NOT_FOUND);
    return attendance;
};
/* =========================================================
   UPDATE ATTENDANCE
========================================================= */
export const updateEmployeeAttendance = async (organizationId, id, data) => {
    const attendance = await EmployeeAttendance.findOneAndUpdate({ _id: id, organizationId }, data, {
        new: true,
        runValidators: true,
    })
        .populate('markedBy', 'name email')
        .populate('employees.employeeId', 'name email');
    if (!attendance)
        throw new AppError('Employee attendance not found', STATUS_CODES.NOT_FOUND);
    return attendance;
};
/* =========================================================
   DELETE ATTENDANCE
========================================================= */
export const deleteEmployeeAttendance = async (organizationId, id) => {
    const attendance = await EmployeeAttendance.findOneAndDelete({ _id: id, organizationId });
    if (!attendance)
        throw new AppError('Employee attendance not found', STATUS_CODES.NOT_FOUND);
    return attendance;
};
