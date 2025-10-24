import Database, {
  type Database as BetterSqlite3Database,
} from "better-sqlite3";

const db: BetterSqlite3Database = new Database("database.db");

export { db };
export type { BetterSqlite3Database };
