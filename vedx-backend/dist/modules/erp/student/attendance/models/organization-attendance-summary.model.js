import mongoose, { Schema } from 'mongoose';
const organizationAttendanceSummarySchema = new Schema({
    organizationId: { type: Schema.Types.ObjectId, ref: 'Organization' },
    academicYearId: { type: Schema.Types.ObjectId, ref: 'AcademicYear' },
    totalDays: { type: Number, default: 0 },
    statusCount: {
        p: { type: Number, default: 0 },
        a: { type: Number, default: 0 },
        l: { type: Number, default: 0 },
        h: { type: Number, default: 0 },
    },
    percentage: { type: Number, default: 0 },
}, { timestamps: true });
organizationAttendanceSummarySchema.index({ organizationId: 1, academicYearId: 1 }, { unique: true });
export const OrganizationAttendanceSummary = mongoose.model('OrganizationAttendanceSummary', organizationAttendanceSummarySchema);
