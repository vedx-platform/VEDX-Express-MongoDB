export type HealthStatus = 'up' | 'down';

export interface HealthIndicatorResult {
  status: HealthStatus;
  responseTimeMs: number;
  message?: string;
  details?: Record<string, unknown>;
}

export interface HealthCheckResponse {
  status: 'healthy' | 'unhealthy';
  timestamp: string;
  uptimeSeconds: number;
  version?: string;
  checks?: Record<string, HealthIndicatorResult>;
}

export interface IHealthIndicator {
  readonly name: string;
  check(): Promise<HealthIndicatorResult>;
}
