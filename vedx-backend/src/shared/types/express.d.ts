import * as express from 'express';
import type { AuthContext } from '../middleware/auth.middleware.js';

export { AuthContext };

declare global {
  namespace Express {
    interface Request {
      id?: string;
      log?: import('pino').Logger;
      auth?: AuthContext;
      permission?: {
        allowed: boolean;
        scope: bigint;
        bit: number;
        grantedFor?: string;
      };
      sanitizedQuery?: Record<string, any>;
      sanitizedParams?: Record<string, any>;
    }
  }
}

export interface AuthenticatedRequest extends express.Request {
  auth: AuthContext;
  permission?: {
    allowed: boolean;
    scope: bigint;
    bit: number;
    grantedFor?: string;
  };
  sanitizedQuery?: Record<string, any>;
  sanitizedParams?: Record<string, any>;
}
