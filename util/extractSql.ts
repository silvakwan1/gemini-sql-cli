function extractSql(text: string): string {
  let t = String(text).trim();
  // remove cercas de código markdown
  t = t.replace(/^```(?:sql)?\s*/i, "");
  t = t.replace(/```$/i, "");
  // remove a primeira linha "sql"
  t = t.replace(/^sql\s*\r?\n/i, "");
  return t.trim();
}
export { extractSql };
