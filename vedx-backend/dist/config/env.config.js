import dotenv from 'dotenv';
import { validateEnv } from './env.validation.js';
dotenv.config();
export const config = validateEnv(process.env);
export default config;
