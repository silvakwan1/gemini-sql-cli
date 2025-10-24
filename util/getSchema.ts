import Database from "better-sqlite3";
import { readFileSync } from "node:fs";
import path from "node:path";
import { db } from "../db.js";

async function getSchema() {
  try {
    const schemaPath = await path.join(process.cwd(), "table.sql");
    const raw = await readFileSync(schemaPath, "utf-8");

    const normalized = raw
      .replace(
        /\bINT\s+AUTO_INCREMENT\s+PRIMARY\s+KEY\b/gi,
        "INTEGER PRIMARY KEY AUTOINCREMENT"
      )
      .replace(/\s+ON\s+UPDATE\s+CURRENT_TIMESTAMP/gi, "")
      .replace(/\bBOOLEAN\b/gi, "INTEGER");
    db.pragma("foreign_keys = ON");
    db.exec(normalized);
    return raw;
  } catch (e) {
    console.warn("Não foi possível aplicar table.sql automaticamente:", e);
  }
}

export { getSchema };
