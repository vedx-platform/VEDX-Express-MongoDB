import type { Request, Response } from 'express';
import { OtpService } from './otp.service.js';
import { asyncHandlerUtil } from '../../../../shared/utils/async-handler.util.js';
import { successResponse } from '../../../../shared/utils/response.util.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';

export class OtpController {
  static sendOTP = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const result = await OtpService.sendOTP(req.body);
    successResponse(res, result, 'OTP sent successfully', STATUS_CODES.OK);
  });

  static resendOTP = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const result = await OtpService.resendOTP(req.body);
    successResponse(res, result, 'OTP resent successfully', STATUS_CODES.OK);
  });

  static verifyOTP = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const result = await OtpService.verifyOTP(req.body);
    successResponse(res, result, 'OTP verified successfully', STATUS_CODES.OK);
  });
}
