import { z } from 'zod';
import {
  completeRegistrationSchema,
  getLoginAccountsSchema,
  loginPasswordSchema,
  changePasswordSchema,
  resetPasswordSchema,
} from './auth.schema.js';

export type CompleteRegistrationInput = z.infer<typeof completeRegistrationSchema>;

export type GetLoginAccountsInput = z.infer<typeof getLoginAccountsSchema>;

export type LoginPasswordInput = z.infer<typeof loginPasswordSchema> & {
  ip?: string;
  userAgent?: string;
};

export interface SwitchMembershipInput {
  userId: string;
  sessionId: string;
  membershipId: string;
}

export type ChangePasswordInput = z.infer<typeof changePasswordSchema> & {
  userId: string;
};

export type ResetPasswordInput = z.infer<typeof resetPasswordSchema>;
