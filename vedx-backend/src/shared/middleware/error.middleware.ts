import { Request, Response, NextFunction } from 'express';
import { logger, captureException } from '../observability/index.js';
import { AppError } from '../errors/app-error.js';
import config from '../../config/index.js';

export const errorConverter = (
  err: any,
  _req: Request,
  _res: Response,
  next: NextFunction,
): void => {
  let error = err;

  if (!(error instanceof AppError)) {
    let statusCode = error.statusCode || 500;
    let message = error.message || 'Internal Server Error';

    // JWT errors
    if (error.name === 'JsonWebTokenError' || error.name === 'TokenExpiredError') {
      statusCode = 401;
      message = 'Invalid or expired token';
    }

    error = new AppError(message, statusCode, false);
    error.stack = err.stack;
  }

  next(error);
};

export const errorHandler = (err: any, req: Request, res: Response, _next: NextFunction): void => {
  let { statusCode, message, isOperational, stack } = err;
  const requestId = (req.id ||
    req.headers['x-request-id'] ||
    res.getHeader('X-Request-Id') ||
    'unknown') as string;
  const auth = (req as any).auth;

  // Capture non-operational / 5xx errors to Sentry
  if (!isOperational || statusCode >= 500) {
    captureException(err, {
      requestId,
      userId: auth?.userId,
      organizationId: auth?.organizationId,
      path: req.originalUrl,
      method: req.method,
      extra: {
        statusCode,
        isOperational,
      },
    });
  }

  // Mask internal error details in production for unhandled exceptions
  if (config.nodeEnv === 'production' && !isOperational) {
    statusCode = 500;
    message = 'Internal Server Error';
  }

  // Structured logging via Pino
  logger.error(
    {
      err,
      requestId,
      statusCode,
      url: req.originalUrl,
      method: req.method,
      ...(auth?.userId && { userId: auth.userId }),
      ...(auth?.organizationId && { organizationId: auth.organizationId }),
    },
    `Request Error: ${message}`,
  );

  // Standardized API error contract
  const response = {
    success: false,
    message,
    code: statusCode,
    requestId,
    ...(config.nodeEnv === 'development' && { stack }),
  };

  res.status(statusCode).json(response);
};
