import postgres from 'postgres';
import { drizzle, PostgresJsDatabase } from 'drizzle-orm/postgres-js';
import * as schema from '../db/schema/index.js';
import config from '../config/index.js';
import { logger } from '../shared/observability/index.js';

let queryClient: postgres.Sql | null = null;
let dbInstance: PostgresJsDatabase<typeof schema> | null = null;

export async function initializeDatabase(): Promise<PostgresJsDatabase<typeof schema>> {
  if (dbInstance) {
    return dbInstance;
  }

  logger.info(
    {
      host: config.dbHost,
      port: config.dbPort,
      database: config.dbName,
      maxConnections: config.dbMaxConnections,
      idleTimeout: config.dbIdleTimeout,
    },
    'Initializing PostgreSQL connection pool...',
  );

  const poolOptions: postgres.Options<Record<string, never>> = {
    host: config.dbHost,
    port: config.dbPort,
    database: config.dbName,
    username: config.dbUser,
    password: config.dbPassword,
    max: config.dbMaxConnections,
    idle_timeout: config.dbIdleTimeout,
    connect_timeout: config.dbConnectTimeout,
    max_lifetime: config.dbMaxLifetime,
    ssl: config.dbSsl,
    onnotice: (notice) => logger.debug(`[PG Notice] ${notice.message}`),
  };

  queryClient = config.databaseUrl
    ? postgres(config.databaseUrl, {
        max: config.dbMaxConnections,
        idle_timeout: config.dbIdleTimeout,
        connect_timeout: config.dbConnectTimeout,
        max_lifetime: config.dbMaxLifetime,
        ssl: config.dbSsl,
      })
    : postgres(poolOptions);

  try {
    const [{ result }] = await queryClient`SELECT 1 + 1 AS result`;
    if (result !== 2) {
      throw new Error('Database ping check failed');
    }
    logger.info('✅ PostgreSQL connection pool established successfully');
  } catch (error) {
    logger.error({ err: error }, '❌ Failed to establish connection pool to PostgreSQL');
    throw error;
  }

  dbInstance = drizzle(queryClient, {
    schema,
    logger: process.env.NODE_ENV === 'development',
  });

  return dbInstance;
}

export default async (): Promise<void> => {
  await initializeDatabase();
};

export function getDb(): PostgresJsDatabase<typeof schema> {
  if (!dbInstance) {
    throw new Error('Database pool has not been initialized. Call initializeDatabase() first.');
  }
  return dbInstance;
}

export function getQueryClient(): postgres.Sql | null {
  return queryClient;
}

export async function closeDatabase(): Promise<void> {
  if (queryClient) {
    logger.info('Closing PostgreSQL connection pool...');
    await queryClient.end({ timeout: 5 });
    queryClient = null;
    dbInstance = null;
    logger.info('✅ PostgreSQL connection pool closed');
  }
}
