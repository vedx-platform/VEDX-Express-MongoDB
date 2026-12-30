import { z } from 'zod';
import { StorageProvider } from './env.types.js';
export const envSchema = z
    .object({
    NODE_ENV: z.enum(['development', 'production', 'test']).default('development'),
    PORT: z.coerce.number().int().positive().default(5000),
    SERVER_URL: z.string().default('http://localhost:5000'),
    // Authentication & Security
    JWT_SECRET: z.string().min(1, 'JWT_SECRET is required'),
    JWT_ACCESS_EXPIRATION_MINUTES: z.string().default('30m'),
    HASH_SALT: z.coerce.number().int().default(10),
    TEST_OTP: z.string().optional(),
    // CORS & Rate Limiting
    CORS_ORIGIN: z.string().default('*'),
    CORS_ENABLED: z
        .union([z.boolean(), z.string()])
        .transform((val) => (typeof val === 'string' ? val.toLowerCase() === 'true' : Boolean(val)))
        .default(true),
    RATE_LIMIT_WINDOW_MINUTES: z.coerce.number().int().positive().default(15),
    RATE_LIMIT_MAX_REQUESTS: z.coerce.number().int().positive().default(100),
    TRUST_PROXY: z
        .union([z.boolean(), z.string()])
        .transform((val) => (typeof val === 'string' ? val.toLowerCase() === 'true' : Boolean(val)))
        .default(true),
    // Database (PostgreSQL)
    DATABASE_URL: z.string().optional(),
    DB_HOST: z.string().default('localhost'),
    DB_PORT: z.coerce.number().int().positive().default(5432),
    DB_NAME: z.string().default('vedx'),
    DB_USER: z.string().default('postgres'),
    DB_PASSWORD: z.string().default('postgres'),
    DB_MAX_CONNECTIONS: z.coerce.number().int().positive().default(20),
    DB_IDLE_TIMEOUT: z.coerce.number().int().positive().default(30),
    DB_CONNECT_TIMEOUT: z.coerce.number().int().positive().default(10),
    DB_MAX_LIFETIME: z.coerce.number().int().positive().default(1800),
    DB_SSL: z
        .union([z.boolean(), z.string()])
        .transform((val) => (typeof val === 'string' ? val.toLowerCase() === 'true' : Boolean(val)))
        .default(false),
    // Redis
    REDIS_URI: z.string().default('redis://localhost:6379'),
    REDIS_MAX_RETRIES: z.coerce.number().nullable().default(null),
    REDIS_ENABLE_READY_CHECK: z
        .union([z.boolean(), z.string()])
        .transform((val) => (typeof val === 'string' ? val.toLowerCase() === 'true' : Boolean(val)))
        .default(false),
    REDIS_LAZY_CONNECT: z
        .union([z.boolean(), z.string()])
        .transform((val) => (typeof val === 'string' ? val.toLowerCase() === 'true' : Boolean(val)))
        .default(true),
    // Storage (S3-Compatible)
    STORAGE_PROVIDER: z.enum(StorageProvider).default(StorageProvider.R2),
    STORAGE_ENDPOINT: z.string().optional(),
    STORAGE_REGION: z.string().default('auto'),
    STORAGE_BUCKET: z.string().min(1, 'STORAGE_BUCKET is required'),
    STORAGE_ACCESS_KEY: z.string().min(1, 'STORAGE_ACCESS_KEY is required'),
    STORAGE_SECRET_KEY: z.string().min(1, 'STORAGE_SECRET_KEY is required'),
    STORAGE_PUBLIC_URL: z.string().optional(),
    STORAGE_SIGNED_URL_EXPIRY_SECONDS: z.coerce.number().int().positive().default(3600),
    STORAGE_FORCE_PATH_STYLE: z
        .union([z.boolean(), z.string()])
        .transform((val) => (typeof val === 'string' ? val.toLowerCase() === 'true' : Boolean(val)))
        .default(false),
    // Email (Optional)
    EMAIL_HOST: z.string().optional(),
    EMAIL_PORT: z.coerce.number().optional(),
    EMAIL_SECURE: z
        .union([z.boolean(), z.string()])
        .transform((val) => (typeof val === 'string' ? val.toLowerCase() === 'true' : Boolean(val)))
        .optional(),
    EMAIL_USER: z.string().optional(),
    EMAIL_PASS: z.string().optional(),
    // Observability & Monitoring
    LOG_LEVEL: z.enum(['fatal', 'error', 'warn', 'info', 'debug', 'trace']).default('info'),
    SENTRY_DSN: z.string().url().optional().or(z.literal('')),
    SENTRY_ENVIRONMENT: z.string().default('development'),
    SENTRY_TRACES_SAMPLE_RATE: z.coerce.number().min(0).max(1).default(0.1),
    METRICS_ENABLED: z
        .union([z.boolean(), z.string()])
        .transform((val) => (typeof val === 'string' ? val.toLowerCase() === 'true' : Boolean(val)))
        .default(true),
    METRICS_AUTH_TOKEN: z.string().optional(),
    HEALTH_CHECK_TIMEOUT_MS: z.coerce.number().int().positive().default(3000),
})
    .superRefine((data, ctx) => {
    if (data.STORAGE_PROVIDER === StorageProvider.R2 && !data.STORAGE_ENDPOINT) {
        ctx.addIssue({
            code: z.ZodIssueCode.custom,
            message: 'STORAGE_ENDPOINT is required when STORAGE_PROVIDER is "r2"',
            path: ['STORAGE_ENDPOINT'],
        });
    }
});
export function validateEnv(raw) {
    const result = envSchema.safeParse(raw);
    if (!result.success) {
        const formatted = result.error.issues
            .map((issue) => `  - ${issue.path.join('.')}: ${issue.message}`)
            .join('\n');
        console.error(`❌ Environment variable validation failed:\n${formatted}`);
        throw new Error(`Environment validation error:\n${formatted}`);
    }
    const data = result.data;
    return {
        nodeEnv: data.NODE_ENV,
        port: data.PORT,
        serverUrl: data.SERVER_URL,
        jwtSecret: data.JWT_SECRET,
        jwtAccessExpirationMinutes: data.JWT_ACCESS_EXPIRATION_MINUTES,
        hashSalt: data.HASH_SALT,
        testOtp: data.TEST_OTP,
        corsOrigin: data.CORS_ORIGIN,
        corsEnabled: data.CORS_ENABLED,
        rateLimitWindowMinutes: data.RATE_LIMIT_WINDOW_MINUTES,
        rateLimitMaxRequests: data.RATE_LIMIT_MAX_REQUESTS,
        trustProxy: data.TRUST_PROXY,
        databaseUrl: data.DATABASE_URL,
        dbHost: data.DB_HOST,
        dbPort: data.DB_PORT,
        dbName: data.DB_NAME,
        dbUser: data.DB_USER,
        dbPassword: data.DB_PASSWORD,
        dbMaxConnections: data.DB_MAX_CONNECTIONS,
        dbIdleTimeout: data.DB_IDLE_TIMEOUT,
        dbConnectTimeout: data.DB_CONNECT_TIMEOUT,
        dbMaxLifetime: data.DB_MAX_LIFETIME,
        dbSsl: data.DB_SSL,
        redisUri: data.REDIS_URI,
        redisMaxRetries: data.REDIS_MAX_RETRIES,
        redisEnableReadyCheck: data.REDIS_ENABLE_READY_CHECK,
        redisLazyConnect: data.REDIS_LAZY_CONNECT,
        storageProvider: data.STORAGE_PROVIDER,
        storageEndpoint: data.STORAGE_ENDPOINT,
        storageRegion: data.STORAGE_REGION,
        storageBucket: data.STORAGE_BUCKET,
        storageAccessKey: data.STORAGE_ACCESS_KEY,
        storageSecretKey: data.STORAGE_SECRET_KEY,
        storagePublicUrl: data.STORAGE_PUBLIC_URL,
        storageSignedUrlExpirySeconds: data.STORAGE_SIGNED_URL_EXPIRY_SECONDS,
        storageForcePathStyle: data.STORAGE_FORCE_PATH_STYLE,
        emailHost: data.EMAIL_HOST,
        emailPort: data.EMAIL_PORT,
        emailSecure: data.EMAIL_SECURE,
        emailUser: data.EMAIL_USER,
        emailPass: data.EMAIL_PASS,
        logLevel: data.LOG_LEVEL,
        sentryDsn: data.SENTRY_DSN || undefined,
        sentryEnvironment: data.SENTRY_ENVIRONMENT,
        sentryTracesSampleRate: data.SENTRY_TRACES_SAMPLE_RATE,
        metricsEnabled: data.METRICS_ENABLED,
        metricsAuthToken: data.METRICS_AUTH_TOKEN,
        healthCheckTimeoutMs: data.HEALTH_CHECK_TIMEOUT_MS,
    };
}
export default validateEnv;
