import { db } from "./db.js";
import { ai } from "./lib/gemini.js";
import { extractSql } from "./util/extractSql.js";
import { Input } from "./util/input.js";
import { isSqlCommand } from "./util/isSqlCommand.js";
import { prompt } from "./util/prompt.js";

async function generateContent(schemaApplied: string) {
  try {
    const modelName = "gemini-2.5-flash"; // Modelo rápido e capaz para texto

    const sqlContext = await prompt(schemaApplied);

    const userQuestion = await Input("Digite sua pergunta sobre SQL: ");

    const fullPrompt = sqlContext + "\n\nPergunta: " + userQuestion;

    const response = await ai.models.generateContent({
      model: modelName,
      contents: fullPrompt,
      config: {
        temperature: 0.1,
        maxOutputTokens: 1000,
        candidateCount: 1,
      },
    });

    const respostaTexto =
      (response as any).text ?? (response as any)?.response?.text ?? "";

    const sqlOnly = extractSql(String(respostaTexto));

    console.log("--- RESPOSTA DO ASSISTENTE SQL ---");
    console.log("sql");
    console.log(sqlOnly);
    console.log("-----------------------------------");

    const ehSql = await isSqlCommand(sqlOnly);
    if (ehSql && sqlOnly) {
      const isSelect = /^\s*(with|select)\b/i.test(sqlOnly);

      if (isSelect) {
        const rows = db.prepare(sqlOnly).all();
        console.log("Resultado da execução do SELECT:");
        console.table(rows);
      } else {
        const resp = db.prepare(sqlOnly).run();
        console.log("Resultado da execução do comando SQL:");
        console.table([
          { changes: resp.changes, lastInsertRowid: resp.lastInsertRowid },
        ]);
      }
    }
  } catch (error) {
    console.error("Ocorreu um erro ao chamar a API do Gemini:", error);
  }
}

export { generateContent };
