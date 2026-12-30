import mongoose, { Schema } from 'mongoose';
const stopSchema = new Schema({
    organizationId: {
        type: Schema.Types.ObjectId,
        ref: 'Organization',
        required: true,
    },
    name: { type: String, required: true }, // e.g., "Main Market Stop"
    latitude: { type: Number },
    longitude: { type: Number },
    pickupTime: { type: String }, // e.g., "07:30 AM"
    dropTime: { type: String }, // e.g., "03:30 PM"
    order: { type: Number }, // sequence in route
}, { timestamps: true });
export const Stop = mongoose.model('Stop', stopSchema);
