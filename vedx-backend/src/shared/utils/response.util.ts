import { Response } from 'express';
import { STATUS_CODES } from '../constants/status-codes.js';

export const successResponse = <T>(
  res: Response,
  data: T,
  message: string = 'Success',
  statusCode: number = STATUS_CODES.OK,
): void => {
  res.status(statusCode).json({
    success: true,
    message,
    data,
    statusCode,
  });
};
