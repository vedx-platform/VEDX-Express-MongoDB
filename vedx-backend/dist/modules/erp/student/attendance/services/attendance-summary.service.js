import mongoose from 'mongoose';
import { AttendanceSummary } from '../models/attendance-summary.model.js';
import { AcademicUnitAttendanceSummary } from '../models/academic-unit-attendance-summary.model.js';
import { AcademicUnitAttendanceDateSummary } from '../models/academic-unit-attendance-date-summary.model.js';
import { OrganizationAttendanceSummary } from '../models/organization-attendance-summary.model.js';
import { OrganizationAttendanceDateSummary } from './organization-attendance-date-summary.model.js';
import { AttendanceStatus } from '../../../../../shared/enums/attendance-status.enum.js';
export const updateAttendanceSummaries = async ({ organizationId, academicYearId, academicUnitId, date, records, markedBy, }) => {
    const statusCounter = {
        [AttendanceStatus.PRESENT]: 0,
        [AttendanceStatus.ABSENT]: 0,
        [AttendanceStatus.LATE]: 0,
        [AttendanceStatus.HALF_DAY]: 0,
        [AttendanceStatus.EXCUSED]: 0,
    };
    for (const r of records)
        statusCounter[r.status]++;
    /* ================= STUDENT SUMMARY ================= */
    const studentOps = records.map((r) => ({
        updateOne: {
            filter: {
                organizationId,
                academicYearId,
                studentId: r.studentId,
            },
            update: {
                $inc: {
                    totalDays: 1,
                    [`statusCount.${r.status}`]: 1,
                },
                $setOnInsert: { academicUnitId: new mongoose.Types.ObjectId(academicUnitId) },
            },
            upsert: true,
        },
    }));
    await AttendanceSummary.bulkWrite(studentOps);
    /* ================= ACADEMIC UNIT (YEAR) ================= */
    await AcademicUnitAttendanceSummary.updateOne({ organizationId, academicYearId, academicUnitId }, {
        $inc: {
            totalDays: records.length,
            ...Object.fromEntries(Object.entries(statusCounter).map(([k, v]) => [`statusCount.${k}`, v])),
        },
    }, { upsert: true });
    /* ================= ACADEMIC UNIT (DATE) ================= */
    await AcademicUnitAttendanceDateSummary.updateOne({ organizationId, academicUnitId, date }, {
        $inc: {
            totalStudents: records.length,
            ...Object.fromEntries(Object.entries(statusCounter).map(([k, v]) => [`statusCount.${k}`, v])),
        },
        $set: { markedBy },
    }, { upsert: true });
    /* ================= ORG (YEAR) ================= */
    await OrganizationAttendanceSummary.updateOne({ organizationId, academicYearId }, {
        $inc: {
            totalDays: records.length,
            ...Object.fromEntries(Object.entries(statusCounter).map(([k, v]) => [`statusCount.${k}`, v])),
        },
    }, { upsert: true });
    /* ================= ORG (DATE) ================= */
    await OrganizationAttendanceDateSummary.updateOne({ organizationId, date }, {
        $inc: {
            totalStudents: records.length,
            ...Object.fromEntries(Object.entries(statusCounter).map(([k, v]) => [`statusCount.${k}`, v])),
        },
    }, { upsert: true });
};
