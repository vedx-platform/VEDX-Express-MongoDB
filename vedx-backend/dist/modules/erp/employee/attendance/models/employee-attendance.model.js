// src/attendance/employeeAttendance/employeeAttendance.model.ts
import mongoose, { Schema } from 'mongoose';
import { AttendanceStatus } from '../../../../../shared/enums/attendance-status.enum.js';
const employeeAttendanceSchema = new Schema({
    organizationId: {
        type: Schema.Types.ObjectId,
        ref: 'Organization',
        required: true,
    },
    date: { type: Date, required: true, index: true },
    markedBy: { type: Schema.Types.ObjectId, ref: 'User' },
    // Array of employee attendance objects
    employees: [
        {
            employeeId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
            status: {
                type: String,
                enum: Object.values(AttendanceStatus),
                default: AttendanceStatus.PRESENT,
            },
            checkInTime: { type: Date },
            checkOutTime: { type: Date },
            remarks: { type: String },
        },
    ],
    // Attendance stats for quick reference
    stats: {
        totalEmployees: { type: Number, default: 0 },
        presentCount: { type: Number, default: 0 },
        absentCount: { type: Number, default: 0 },
        leaveCount: { type: Number, default: 0 },
        lateCount: { type: Number, default: 0 },
    },
}, { timestamps: true });
employeeAttendanceSchema.index({ organizationId: 1, date: 1 });
export const EmployeeAttendance = mongoose.model('EmployeeAttendance', employeeAttendanceSchema);
