import dotenv from 'dotenv';
import { validateEnv } from './env.validation.js';
import type { EnvConfig } from './env.types.js';

dotenv.config();

export const config: EnvConfig = validateEnv(process.env);

export default config;
