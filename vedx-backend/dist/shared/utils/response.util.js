import { STATUS_CODES } from '../constants/status-codes.js';
export const successResponse = (res, data, message = 'Success', statusCode = STATUS_CODES.OK) => {
    res.status(statusCode).json({
        success: true,
        message,
        data,
        statusCode,
    });
};
