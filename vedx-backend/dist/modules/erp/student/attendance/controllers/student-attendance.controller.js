import { markAcademicUnitAttendance, markStudentAttendance, } from '../services/student-attendance.service.js';
import asyncHandlerUtil from '../../../../../shared/utils/async-handler.util.js';
import { successResponse } from '../../../../../shared/utils/response.util.js';
import { STATUS_CODES } from '../../../../../shared/constants/status-codes.js';
/* ================= STUDENT ================= */
export const markStudent = asyncHandlerUtil(async (req, res) => {
    const auth = {
        organizationId: String(req.auth.organizationId),
        membershipId: String(req.auth.membershipId),
    };
    const data = await markStudentAttendance(req.body, auth);
    successResponse(res, data, 'Student attendance marked', STATUS_CODES.CREATED);
});
/* ================= ACADEMIC UNIT ================= */
export const markAcademicUnit = asyncHandlerUtil(async (req, res) => {
    const auth = {
        organizationId: String(req.auth.organizationId),
        membershipId: String(req.auth.membershipId),
    };
    const result = await markAcademicUnitAttendance(req.body, auth);
    successResponse(res, result, 'Academic unit attendance marked', STATUS_CODES.CREATED);
});
