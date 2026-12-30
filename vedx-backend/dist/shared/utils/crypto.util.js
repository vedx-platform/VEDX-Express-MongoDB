import bcrypt from 'bcrypt';
import crypto from 'crypto';
import config from '../../config/index.js';
export const hashData = async (data) => {
    return await bcrypt.hash(data, 12);
};
export const compareData = async (data, hash) => {
    return await bcrypt.compare(data, hash);
};
export const hashDeterministic = (data) => {
    return crypto.createHmac('sha256', config.jwtSecret).update(data).digest('hex');
};
