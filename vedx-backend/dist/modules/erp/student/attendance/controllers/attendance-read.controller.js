import * as service from '../services/attendance-read.service.js';
import asyncHandlerUtil from '../../../../../shared/utils/async-handler.util.js';
import { successResponse } from '../../../../../shared/utils/response.util.js';
import { getStudentMonthlyAttendance } from '../services/attendance-read.service.js';
/* ================= STUDENT ================= */
export const getStudentDate = asyncHandlerUtil(async (req, res) => {
    const data = await service.getStudentDateAttendance(String(req.auth.organizationId), String(req.params.studentId), new Date(String(req.params.date)));
    successResponse(res, data, 'Student attendance fetched');
});
export const getStudentMonth = asyncHandlerUtil(async (req, res) => {
    const data = await service.getStudentMonthSummary(String(req.auth.organizationId), String(req.params.studentId), String(req.params.academicYearId), Number(req.params.month));
    successResponse(res, data, 'Student monthly summary');
});
export const getStudentYear = asyncHandlerUtil(async (req, res) => {
    const data = await service.getStudentYearSummary(String(req.auth.organizationId), String(req.params.studentId), String(req.params.academicYearId));
    successResponse(res, data, 'Student yearly summary');
});
export const getStudentMonthlyAttendanceCtrl = asyncHandlerUtil(async (req, res) => {
    const studentId = String(req.params.studentId);
    const { academicYearId, year, month } = req.query;
    const data = await getStudentMonthlyAttendance(String(req.auth.organizationId), studentId, academicYearId, Number(year), Number(month));
    successResponse(res, data, 'Student monthly attendance fetched');
});
/* ================= ACADEMIC UNIT ================= */
export const getAcademicUnitDate = asyncHandlerUtil(async (req, res) => {
    const data = await service.getAcademicUnitDateSummary(String(req.auth.organizationId), String(req.params.academicUnitId), new Date(String(req.params.date)));
    successResponse(res, data, 'Academic unit date summary');
});
export const getAcademicUnitYear = asyncHandlerUtil(async (req, res) => {
    const data = await service.getAcademicUnitYearSummary(String(req.auth.organizationId), String(req.params.academicUnitId), String(req.params.academicYearId));
    successResponse(res, data, 'Academic unit yearly summary');
});
/* ================= ORGANIZATION ================= */
export const getOrganizationDate = asyncHandlerUtil(async (req, res) => {
    const data = await service.getOrganizationDateSummary(String(req.auth.organizationId), new Date(String(req.params.date)));
    successResponse(res, data, 'Organization date summary');
});
export const getOrganizationYear = asyncHandlerUtil(async (req, res) => {
    const data = await service.getOrganizationYearSummary(String(req.auth.organizationId), String(req.params.academicYearId));
    successResponse(res, data, 'Organization yearly summary');
});
