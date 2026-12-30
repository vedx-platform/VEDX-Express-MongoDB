import mongoose, { Schema } from 'mongoose';
import { TransportAssignmentStatus } from '../../../../../shared/enums/transport.enum.js';
const transportAssignmentSchema = new Schema({
    studentId: {
        type: Schema.Types.ObjectId,
        ref: 'User',
        required: true,
    },
    organizationId: {
        type: Schema.Types.ObjectId,
        ref: 'Organization',
        required: true,
    },
    vehicleId: {
        type: Schema.Types.ObjectId,
        ref: 'Vehicle',
        required: true,
    },
    routeId: {
        type: Schema.Types.ObjectId,
        ref: 'Route',
        required: true,
    },
    stopId: {
        type: Schema.Types.ObjectId,
        ref: 'Stop',
        required: true,
    },
    seatNo: { type: String },
    pickupLocation: { type: String },
    dropLocation: { type: String },
    status: {
        type: String,
        enum: Object.values(TransportAssignmentStatus),
        default: TransportAssignmentStatus.ACTIVE,
    },
}, { timestamps: true });
transportAssignmentSchema.index({ studentId: 1, organizationId: 1 }, { unique: true });
export const TransportAssignment = mongoose.model('TransportAssignment', transportAssignmentSchema);
