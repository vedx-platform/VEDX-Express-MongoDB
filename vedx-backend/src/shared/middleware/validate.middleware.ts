import { Request, Response, NextFunction, RequestHandler } from 'express';
import { ZodTypeAny } from 'zod';
import { AppError } from '../errors/app-error.js';
import { STATUS_CODES } from '../constants/status-codes.js';

export type ValidationSource = 'body' | 'query' | 'params';

/**
 * Middleware to validate incoming request data against a Zod schema.
 * Supports validation for body, query, and params.
 *
 * @param schema - Zod validation schema
 * @param source - Request property to validate ('body' | 'query' | 'params')
 * @returns Express middleware
 */
export const validateRequest = (
  schema: ZodTypeAny,
  source: ValidationSource = 'body',
): RequestHandler => {
  return (req: Request, _res: Response, next: NextFunction): void => {
    if (!schema || typeof schema.safeParse !== 'function') {
      return next(
        new AppError('Valid Zod validation schema is required', STATUS_CODES.INTERNAL_SERVER_ERROR),
      );
    }

    let dataToValidate: unknown;

    switch (source) {
      case 'query':
        dataToValidate =
          req.sanitizedQuery && Object.keys(req.sanitizedQuery).length > 0
            ? req.sanitizedQuery
            : req.query;
        break;
      case 'params':
        dataToValidate =
          req.sanitizedParams && Object.keys(req.sanitizedParams).length > 0
            ? req.sanitizedParams
            : req.params;
        break;
      case 'body':
      default:
        dataToValidate = req.body;
        break;
    }

    const result = schema.safeParse(dataToValidate);
    if (!result.success) {
      const errorList = result.error.issues || [];
      const errorMessage =
        errorList.length > 0 ? errorList.map((e) => e.message).join(', ') : 'Validation failed';
      return next(new AppError(errorMessage, STATUS_CODES.BAD_REQUEST));
    }

    if (source === 'query') {
      for (const key in req.query) delete (req.query as Record<string, unknown>)[key];
      Object.assign(req.query, result.data);
    } else if (source === 'params') {
      for (const key in req.params) delete (req.params as Record<string, unknown>)[key];
      Object.assign(req.params, result.data);
    } else {
      req.body = result.data;
    }

    return next();
  };
};

// Convenience methods for different sources
export const validateBody = (schema: ZodTypeAny) => validateRequest(schema, 'body');
export const validateQuery = (schema: ZodTypeAny) => validateRequest(schema, 'query');
export const validateParams = (schema: ZodTypeAny) => validateRequest(schema, 'params');
