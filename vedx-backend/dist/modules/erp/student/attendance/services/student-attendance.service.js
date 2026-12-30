import { StudentAttendance } from '../models/student-attendance.model.js';
import { updateAttendanceSummaries } from './attendance-summary.service.js';
import { STATUS_CODES } from '../../../../../shared/constants/status-codes.js';
import { AppError } from '../../../../../shared/errors/app-error.js';
/* =========================================================
   MARK SINGLE STUDENT
========================================================= */
export const markStudentAttendance = async (data, auth) => {
    const exists = await StudentAttendance.findOne({
        organizationId: auth.organizationId,
        studentId: data.studentId,
        date: data.date,
    });
    if (exists) {
        throw new AppError('Attendance already marked', STATUS_CODES.CONFLICT);
    }
    const doc = await StudentAttendance.create({
        ...data,
        organizationId: auth.organizationId,
    });
    await updateAttendanceSummaries({
        organizationId: auth.organizationId,
        academicYearId: data.academicYearId,
        academicUnitId: data.academicUnitId,
        date: data.date,
        records: [{ studentId: data.studentId, status: data.status }],
        markedBy: auth.membershipId,
    });
    return doc;
};
/* =========================================================
   MARK ACADEMIC UNIT (BULK)
========================================================= */
export const markAcademicUnitAttendance = async (data, auth) => {
    const docs = data.records.map((r) => ({
        organizationId: auth.organizationId,
        academicYearId: data.academicYearId,
        academicUnitId: data.academicUnitId,
        studentId: r.studentId,
        date: data.date,
        mode: data.mode,
        status: r.status,
    }));
    await StudentAttendance.insertMany(docs, { ordered: false });
    await updateAttendanceSummaries({
        organizationId: auth.organizationId,
        academicYearId: data.academicYearId,
        academicUnitId: data.academicUnitId,
        date: data.date,
        records: data.records,
        markedBy: auth.membershipId,
    });
    return { marked: docs.length };
};
