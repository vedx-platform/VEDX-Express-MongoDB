import * as Sentry from '@sentry/node';
import config from '../../config/index.js';
import logger from './logger.js';

let isInitialized = false;

export function initSentry(): void {
  if (!config.sentryDsn) {
    logger.debug('Sentry DSN not provided. Sentry exception tracking is disabled.');
    return;
  }

  Sentry.init({
    dsn: config.sentryDsn,
    environment: config.sentryEnvironment || config.nodeEnv,
    tracesSampleRate: config.sentryTracesSampleRate ?? 0.1,
  });

  isInitialized = true;
  logger.info(`🛡️ Sentry initialized in ${config.sentryEnvironment} environment`);
}

export function captureException(
  error: unknown,
  context?: {
    requestId?: string;
    userId?: string;
    organizationId?: string;
    path?: string;
    method?: string;
    extra?: Record<string, unknown>;
  },
): void {
  if (!isInitialized) return;

  Sentry.withScope((scope) => {
    if (context?.requestId) scope.setTag('requestId', context.requestId);
    if (context?.userId) scope.setUser({ id: context.userId });
    if (context?.organizationId) scope.setTag('organizationId', context.organizationId);
    if (context?.path) scope.setTag('path', context.path);
    if (context?.method) scope.setTag('method', context.method);
    if (context?.extra) scope.setExtras(context.extra);

    Sentry.captureException(error);
  });
}

export default {
  initSentry,
  captureException,
};
