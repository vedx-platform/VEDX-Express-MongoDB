import mongoose, { Schema } from 'mongoose';
import { VehicleType } from '../../../../../shared/enums/vehicle-type.enum.js';
import { VehicleStatus } from '../../../../../shared/enums/vehicle-status.enum.js';
const vehicleSchema = new Schema({
    organizationId: {
        type: Schema.Types.ObjectId,
        ref: 'Organization',
        required: true,
        index: true,
    },
    vehicleNumber: { type: String, required: true, unique: true }, // e.g., BR06AB1234
    registrationNumber: { type: String, required: true, trim: true },
    vehicleType: {
        type: String,
        enum: Object.values(VehicleType),
        default: VehicleType.BUS,
    },
    capacity: { type: Number, required: true },
    driverId: { type: Schema.Types.ObjectId, ref: 'User' },
    assistantId: { type: Schema.Types.ObjectId, ref: 'User' },
    routeId: { type: Schema.Types.ObjectId, ref: 'Route' },
    status: {
        type: String,
        enum: Object.values(VehicleStatus),
        default: VehicleStatus.ACTIVE,
    },
}, { timestamps: true });
export const Vehicle = mongoose.model('Vehicle', vehicleSchema);
