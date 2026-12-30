import type { OtpPurpose } from './otp.constants.js';
import type { SendOtpInputBody, VerifyOtpInputBody, ResendOtpInputBody } from './otp.schema.js';

export type SendOtpRequestDto = SendOtpInputBody;

export type VerifyOtpRequestDto = VerifyOtpInputBody;

export type ResendOtpRequestDto = ResendOtpInputBody;

export interface OtpActionResponseDto {
  message: string;
  phone: string;
  purpose: OtpPurpose;
  resendDurationSeconds: number;
  retryAfter: number | null;
  expiresInSeconds: number;
  timestamp: string;
}

export interface VerifyOtpResponseDto {
  verified: boolean;
  phone: string;
  purpose: OtpPurpose;
  challengeToken: string;
  timestamp: string;
}
