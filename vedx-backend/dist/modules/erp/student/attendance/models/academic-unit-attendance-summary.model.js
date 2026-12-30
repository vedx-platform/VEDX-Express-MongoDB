import mongoose, { Schema } from 'mongoose';
const periodAttendanceSummarySchema = new Schema({
    periodId: Schema.Types.ObjectId,
    totalDays: Number,
    statusCount: {
        p: { type: Number, default: 0 },
        a: { type: Number, default: 0 },
        l: { type: Number, default: 0 },
        h: { type: Number, default: 0 },
    },
    percentage: { type: Number, default: 0 },
}, { _id: false });
const academicUnitAttendanceSummarySchema = new Schema({
    organizationId: { type: Schema.Types.ObjectId, ref: 'Organization' },
    academicYearId: { type: Schema.Types.ObjectId, ref: 'AcademicYear' },
    academicUnitId: { type: Schema.Types.ObjectId, ref: 'AcademicUnit' },
    periodSummary: [periodAttendanceSummarySchema],
    totalDays: { type: Number, default: 0 },
    statusCount: {
        p: { type: Number, default: 0 },
        a: { type: Number, default: 0 },
        l: { type: Number, default: 0 },
        h: { type: Number, default: 0 },
    },
    percentage: { type: Number, default: 0 },
}, { timestamps: true });
academicUnitAttendanceSummarySchema.index({ organizationId: 1, academicYearId: 1, academicUnitId: 1 }, { unique: true });
export const AcademicUnitAttendanceSummary = mongoose.model('AcademicUnitAttendanceSummary', academicUnitAttendanceSummarySchema);
