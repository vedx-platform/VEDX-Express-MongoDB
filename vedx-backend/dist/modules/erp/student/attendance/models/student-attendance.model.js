import mongoose, { Schema } from 'mongoose';
import { AttendanceStatus } from '../../../../../shared/enums/attendance-status.enum.js';
import { AttendanceMode } from '../../../../../shared/enums/attendance-mode.enum.js';
const periodSchema = new Schema({
    periodId: Schema.Types.ObjectId,
    status: { type: String, enum: Object.values(AttendanceStatus) },
}, { _id: false });
const schema = new Schema({
    organizationId: { type: Schema.Types.ObjectId, ref: 'Organization' },
    academicYearId: { type: Schema.Types.ObjectId, ref: 'AcademicYear' },
    academicUnitId: { type: Schema.Types.ObjectId, ref: 'AcademicUnit' },
    studentId: { type: Schema.Types.ObjectId, ref: 'Student' },
    date: Date,
    mode: { type: String, enum: Object.values(AttendanceMode) },
    status: { type: String, enum: Object.values(AttendanceStatus) },
    periodAttendance: [periodSchema],
}, { timestamps: true });
schema.index({ organizationId: 1, studentId: 1, date: 1 }, { unique: true });
schema.index({ organizationId: 1, academicUnitId: 1, date: 1 });
export const StudentAttendance = mongoose.model('StudentAttendance', schema);
