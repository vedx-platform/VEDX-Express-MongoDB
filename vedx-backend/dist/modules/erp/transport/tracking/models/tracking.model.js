import mongoose, { Schema } from 'mongoose';
const vehicleTrackingSchema = new Schema({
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
    driverId: {
        type: Schema.Types.ObjectId,
        ref: 'Membership',
        required: true,
    },
    date: { type: Date },
    startTime: { type: Date, default: Date.now },
    endTime: { type: Date },
    tracks: [
        {
            timestamp: { type: Date, default: Date.now },
            stopId: { type: Schema.Types.ObjectId, ref: 'Stop' },
        },
    ],
    currentLocation: {
        timestamp: { type: Date, default: Date.now },
        latitude: { type: Number },
        longitude: { type: Number },
    },
}, { timestamps: true });
export const VehicleTracking = mongoose.model('VehicleTracking', vehicleTrackingSchema);
