import type { SignOptions } from 'jsonwebtoken';

export enum StorageProvider {
  R2 = 'r2',
  S3 = 's3',
  GCP = 'gcp',
}

export type NodeEnv = 'development' | 'production' | 'test';

export interface EnvConfig {
  // Server
  nodeEnv: NodeEnv;
  port: number;
  serverUrl: string;
  jwtSecret: string;
  jwtAccessExpirationMinutes: NonNullable<SignOptions['expiresIn']>;
  hashSalt: number;
  testOtp?: string;
  corsOrigin: string;
  corsEnabled: boolean;
  rateLimitWindowMinutes: number;
  rateLimitMaxRequests: number;
  trustProxy: boolean;

  // Database (PostgreSQL)
  databaseUrl?: string;
  dbHost: string;
  dbPort: number;
  dbName: string;
  dbUser: string;
  dbPassword?: string;
  dbMaxConnections: number;
  dbIdleTimeout: number;
  dbConnectTimeout: number;
  dbMaxLifetime: number;
  dbSsl: boolean;

  // Redis
  redisUri: string;
  redisMaxRetries: number | null;
  redisEnableReadyCheck: boolean;
  redisLazyConnect: boolean;

  // Storage (S3-Compatible)
  storageProvider: StorageProvider;
  storageEndpoint?: string;
  storageRegion: string;
  storageBucket: string;
  storageAccessKey: string;
  storageSecretKey: string;
  storagePublicUrl?: string;
  storageSignedUrlExpirySeconds: number;
  storageForcePathStyle: boolean;

  // Email (Optional)
  emailHost?: string;
  emailPort?: number;
  emailSecure?: boolean;
  emailUser?: string;
  emailPass?: string;

  // Observability & Monitoring
  logLevel: 'fatal' | 'error' | 'warn' | 'info' | 'debug' | 'trace';
  sentryDsn?: string;
  sentryEnvironment: string;
  sentryTracesSampleRate: number;
  metricsEnabled: boolean;
  metricsAuthToken?: string;
  healthCheckTimeoutMs: number;
}

export default EnvConfig;
