import mongoose, { Schema } from 'mongoose';
const organizationAttendanceDateSummary = new Schema({
    organizationId: { type: Schema.Types.ObjectId, ref: 'Organization' },
    date: Date,
    totalStudents: Number,
    statusCount: {
        p: { type: Number, default: 0 },
        a: { type: Number, default: 0 },
        l: { type: Number, default: 0 },
        h: { type: Number, default: 0 },
    },
    percentage: { type: Number, default: 0 },
}, { timestamps: true });
organizationAttendanceDateSummary.index({ organizationId: 1, date: 1 }, { unique: true });
export const OrganizationAttendanceDateSummary = mongoose.model('OrganizationAttendanceDateSummary', organizationAttendanceDateSummary);
