import { StudentAttendance } from '../models/student-attendance.model.js';
import { AttendanceSummary } from '../models/attendance-summary.model.js';
import { AcademicUnitAttendanceSummary } from '../models/academic-unit-attendance-summary.model.js';
import { AcademicUnitAttendanceDateSummary } from '../models/academic-unit-attendance-date-summary.model.js';
import { OrganizationAttendanceSummary } from '../models/organization-attendance-summary.model.js';
import { OrganizationAttendanceDateSummary } from './organization-attendance-date-summary.model.js';
/* =========================================================
   STUDENT
========================================================= */
export const getStudentDateAttendance = async (organizationId, studentId, date) => {
    return StudentAttendance.findOne({ organizationId, studentId, date });
};
export const getStudentYearSummary = async (organizationId, studentId, academicYearId) => {
    return AttendanceSummary.findOne({ organizationId, studentId, academicYearId });
};
export const getStudentMonthlyAttendance = async (organizationId, studentId, academicYearId, year, month) => {
    const startDate = new Date(year, month - 1, 1);
    const endDate = new Date(year, month, 0, 23, 59, 59);
    return StudentAttendance.find({
        organizationId,
        studentId,
        academicYearId,
        date: { $gte: startDate, $lte: endDate },
    })
        .select('date status mode periodAttendance')
        .sort({ date: 1 })
        .lean();
};
export const getStudentMonthSummary = async (organizationId, studentId, academicYearId, month) => {
    const summary = await AttendanceSummary.findOne({
        organizationId,
        studentId,
        academicYearId,
    }).lean();
    if (!summary)
        return null;
    return summary.monthly.find((m) => m.month === month) || null;
};
/* =========================================================
   ACADEMIC UNIT
========================================================= */
export const getAcademicUnitYearSummary = async (organizationId, academicUnitId, academicYearId) => {
    return AcademicUnitAttendanceSummary.findOne({ organizationId, academicUnitId, academicYearId });
};
export const getAcademicUnitDateSummary = async (organizationId, academicUnitId, date) => {
    return AcademicUnitAttendanceDateSummary.findOne({ organizationId, academicUnitId, date });
};
/* =========================================================
   ORGANIZATION
========================================================= */
export const getOrganizationYearSummary = async (organizationId, academicYearId) => {
    return OrganizationAttendanceSummary.findOne({ organizationId, academicYearId });
};
export const getOrganizationDateSummary = async (organizationId, date) => {
    return OrganizationAttendanceDateSummary.findOne({ organizationId, date });
};
