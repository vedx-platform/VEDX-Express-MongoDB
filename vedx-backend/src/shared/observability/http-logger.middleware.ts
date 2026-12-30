import { pinoHttp } from 'pino-http';
import { v4 as uuidv4 } from 'uuid';
import { IncomingMessage, ServerResponse } from 'http';
import { Request } from 'express';
import logger from './logger.js';

export const httpLogger = pinoHttp({
  logger,
  genReqId: (req: IncomingMessage, res: ServerResponse): string => {
    const existingId = req.headers['x-request-id'] as string;
    const requestId = existingId || uuidv4();
    res.setHeader('X-Request-Id', requestId);
    return requestId;
  },
  customLogLevel: (_req: IncomingMessage, res: ServerResponse, err?: Error) => {
    if (res.statusCode >= 500 || err) return 'error';
    if (res.statusCode >= 400) return 'warn';
    return 'info';
  },
  customSuccessMessage: (req: IncomingMessage, res: ServerResponse) => {
    return `${req.method} ${req.url} -> ${res.statusCode}`;
  },
  customErrorMessage: (req: IncomingMessage, res: ServerResponse, err: Error) => {
    return `${req.method} ${req.url} -> ${res.statusCode} | Error: ${err.message}`;
  },
  customProps: (req: IncomingMessage) => {
    const auth = (
      req as unknown as Request & { auth?: { userId?: string; organizationId?: string } }
    ).auth;
    return {
      ...(auth?.userId && { userId: auth.userId }),
      ...(auth?.organizationId && { organizationId: auth.organizationId }),
    };
  },
  autoLogging: {
    ignore: (req: IncomingMessage) => {
      const url = req.url || '';
      return url.startsWith('/health') || url === '/metrics';
    },
  },
});

export default httpLogger;
