import mongoose, { Schema } from 'mongoose';
const periodAttendanceDateSummarySchema = new Schema({
    periodId: Schema.Types.ObjectId,
    totalStudents: Number,
    statusCount: {
        p: { type: Number, default: 0 },
        a: { type: Number, default: 0 },
        l: { type: Number, default: 0 },
        h: { type: Number, default: 0 },
    },
    percentage: { type: Number, default: 0 },
    markedBy: { type: Schema.Types.ObjectId, ref: 'Membership' },
}, { _id: false });
const academicUnitAttendanceDateSummary = new Schema({
    organizationId: { type: Schema.Types.ObjectId, ref: 'Organization' },
    academicUnitId: { type: Schema.Types.ObjectId, ref: 'AcademicUnit' },
    date: Date,
    periodSummary: [periodAttendanceDateSummarySchema],
    totalStudents: Number,
    statusCount: {
        p: { type: Number, default: 0 },
        a: { type: Number, default: 0 },
        l: { type: Number, default: 0 },
        h: { type: Number, default: 0 },
    },
    percentage: { type: Number, default: 0 },
    markedBy: { type: Schema.Types.ObjectId, ref: 'Membership' },
}, { timestamps: true });
academicUnitAttendanceDateSummary.index({ organizationId: 1, academicUnitId: 1, date: 1 }, { unique: true });
export const AcademicUnitAttendanceDateSummary = mongoose.model('AcademicUnitAttendanceDateSummary', academicUnitAttendanceDateSummary);
