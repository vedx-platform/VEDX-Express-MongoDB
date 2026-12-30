import express, { Request, Response, NextFunction } from 'express';
import helmet from 'helmet';
import config from './config/index.js';
import corsMiddleware from './shared/middleware/cors.middleware.js';
import { authLimiter, globalLimiter } from './shared/middleware/rate-limiter.middleware.js';
import { errorHandler, errorConverter } from './shared/middleware/error.middleware.js';
import { xssSanitizer } from './shared/middleware/sanitization.middleware.js';
import { AppError } from './shared/errors/app-error.js';
import { STATUS_CODES } from './shared/constants/status-codes.js';
import { httpLogger, metricsMiddleware, metricsRegistry } from './shared/observability/index.js';
import { healthRoutes } from './shared/health/index.js';
import modules from './modules/index.js';

const app = express();

// Correlation ID & structured HTTP request logging
app.use(httpLogger);

// Prometheus HTTP metrics instrumentation
app.use(metricsMiddleware);

// Security HTTP headers
app.use(helmet());

// Cross-Origin Resource Sharing
app.use(corsMiddleware);

// Global rate limiting
app.use(globalLimiter);

// Parse incoming request payloads
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Input sanitization (XSS protection)
app.use(xssSanitizer);

// Endpoint-specific rate limiting
if (config.nodeEnv === 'production') {
  app.use('/api/auth', authLimiter);
}

// Health check endpoints (/health/live, /health/ready)
app.use('/health', healthRoutes);

// Prometheus metrics endpoint (secured with metricsAuthToken if configured)
app.get('/metrics', async (req: Request, res: Response) => {
  if (!config.metricsEnabled) {
    res.status(STATUS_CODES.NOT_FOUND).send('Metrics disabled');
    return;
  }

  if (config.metricsAuthToken) {
    const authHeader = req.headers.authorization;
    if (!authHeader || authHeader !== `Bearer ${config.metricsAuthToken}`) {
      res.status(STATUS_CODES.UNAUTHORIZED).json({ message: 'Unauthorized metrics access' });
      return;
    }
  }

  try {
    res.set('Content-Type', metricsRegistry.contentType);
    res.end(await metricsRegistry.metrics());
  } catch (err: any) {
    res.status(STATUS_CODES.INTERNAL_SERVER_ERROR).end(err?.message || 'Error collecting metrics');
  }
});

// Root endpoint
app.get('/', (_req: Request, res: Response) => {
  res.send('VEDX Backend API');
});

// Mount application API modules
app.use('/api', modules);

// 404 handler for unmatched routes
app.use((_req: Request, _res: Response, next: NextFunction) => {
  next(new AppError('Endpoint not found', STATUS_CODES.NOT_FOUND));
});

// Error handling pipeline
app.use(errorConverter);
app.use(errorHandler);

export default app;
