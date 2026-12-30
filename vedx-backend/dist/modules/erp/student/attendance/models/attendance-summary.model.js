import mongoose, { Schema } from 'mongoose';
const monthlySchema = new Schema({
    month: Number,
    totalDays: Number,
    statusCount: { p: Number, a: Number, l: Number, h: Number },
    percentage: Number,
}, { _id: false });
const attendanceSummarySchema = new Schema({
    organizationId: { type: Schema.Types.ObjectId, ref: 'Organization' },
    academicYearId: { type: Schema.Types.ObjectId, ref: 'AcademicYear' },
    academicUnitId: { type: Schema.Types.ObjectId, ref: 'AcademicUnit' },
    studentId: { type: Schema.Types.ObjectId, ref: 'Student' },
    totalDays: { type: Number, default: 0 },
    statusCount: {
        p: { type: Number, default: 0 },
        a: { type: Number, default: 0 },
        l: { type: Number, default: 0 },
        h: { type: Number, default: 0 },
    },
    percentage: { type: Number, default: 0 },
    monthly: { type: [monthlySchema], default: [] },
}, { timestamps: true });
attendanceSummarySchema.index({ organizationId: 1, academicYearId: 1, studentId: 1 }, { unique: true });
export const AttendanceSummary = mongoose.model('AttendanceSummary', attendanceSummarySchema);
