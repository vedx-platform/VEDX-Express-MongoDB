import { getDb } from '../../bootstrap/database.bootstrap.js';
export async function withTransaction(fn) {
    return getDb().transaction(fn);
}
