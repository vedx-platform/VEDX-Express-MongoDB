import mongoose, { Schema } from 'mongoose';
const routeSchema = new Schema({
    organizationId: {
        type: Schema.Types.ObjectId,
        ref: 'Organization',
        required: true,
    },
    name: { type: String, required: true }, // e.g., "Route A - Dumraon to School"
    startPoint: { type: String, required: true },
    endPoint: { type: String, required: true },
    totalDistance: { type: Number }, // in km
    estimatedTime: { type: String }, // e.g., "45 mins"
    stops: [
        {
            stopId: { type: Schema.Types.ObjectId, ref: 'Stop' },
        },
    ],
}, { timestamps: true });
export const Route = mongoose.model('Route', routeSchema);
