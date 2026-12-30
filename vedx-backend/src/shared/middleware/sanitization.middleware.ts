import { Request, Response, NextFunction } from 'express';
import { filterXSS } from 'xss';

/**
 * Recursively strips XSS payloads from string values.
 * Traverses nested objects and arrays safely, preserving non-string primitives.
 */
export const sanitizeValue = <T>(value: T): T => {
  if (typeof value === 'string') {
    return filterXSS(value) as unknown as T;
  }
  if (Array.isArray(value)) {
    return value.map((item) => sanitizeValue(item)) as unknown as T;
  }
  if (
    value !== null &&
    typeof value === 'object' &&
    !(value instanceof Date) &&
    !(value instanceof RegExp)
  ) {
    return Object.fromEntries(
      Object.entries(value).map(([k, v]) => [k, sanitizeValue(v)]),
    ) as unknown as T;
  }
  return value;
};

/**
 * Express middleware that sanitizes request body, query parameters, and route parameters
 * against Cross-Site Scripting (XSS) attacks.
 */
export const xssSanitizer = (req: Request, _res: Response, next: NextFunction): void => {
  try {
    // Body: safe to sanitize in-place if present
    if (req.body && typeof req.body === 'object') {
      req.body = sanitizeValue(req.body);
    }

    // Query: preserve original query while populating sanitizedQuery and sanitizing query object
    if (req.query && typeof req.query === 'object') {
      req.sanitizedQuery = sanitizeValue({ ...req.query });
    } else {
      req.sanitizedQuery = {};
    }

    // Params: clone and sanitize into sanitizedParams
    if (req.params && typeof req.params === 'object') {
      req.sanitizedParams = sanitizeValue({ ...req.params });
    } else {
      req.sanitizedParams = {};
    }

    next();
  } catch (error) {
    next(error);
  }
};

export default xssSanitizer;
