import { Request, Response, NextFunction } from 'express';
import { httpRequestDuration, httpRequestsTotal, httpActiveRequests } from './metrics.js';

/**
 * Normalize express route paths to avoid high-cardinality metric labels.
 */
function getNormalizedRoute(req: Request): string {
  if (req.route?.path) {
    const basePath = req.baseUrl || '';
    const routePath =
      typeof req.route.path === 'string' ? req.route.path : req.route.path.toString();
    return `${basePath}${routePath}` || '/';
  }

  // Fallback for requests that didn't hit a matched route (e.g. 404s)
  const path = req.originalUrl?.split('?')[0] || req.url || '/';
  if (path.startsWith('/health') || path === '/metrics' || path === '/') {
    return path;
  }
  return '__unmatched__';
}

export function metricsMiddleware(req: Request, res: Response, next: NextFunction): void {
  // Do not record internal metrics scrape requests
  if (req.path === '/metrics') {
    return next();
  }

  const startTime = process.hrtime();
  httpActiveRequests.inc({ method: req.method });

  res.on('finish', () => {
    httpActiveRequests.dec({ method: req.method });

    const diff = process.hrtime(startTime);
    const durationSeconds = diff[0] + diff[1] / 1e9;
    const route = getNormalizedRoute(req);
    const statusCode = String(res.statusCode);

    httpRequestDuration.observe(
      { method: req.method, route, status_code: statusCode },
      durationSeconds,
    );
    httpRequestsTotal.inc({ method: req.method, route, status_code: statusCode });
  });

  next();
}

export default metricsMiddleware;
