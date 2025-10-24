import { ai } from "../lib/gemini.js";

export async function isSqlCommand(text: string): Promise<boolean> {
  const modelName = "gemini-2.5-flash";
  // Prompt de classificação extremamente restrito para garantir saída booleana
  const classifyPrompt = `Você é um classificador. Tarefa: Dizer se o TEXTO a seguir é PRINCIPALMENTE um comando SQL executável.

Regras:
- Responda estritamente "true" ou "false" (minúsculo), sem explicações.
- Considere como SQL se o texto contiver um ou mais statements SQL válidos (ex.: SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, DROP, TRUNCATE, WITH CTE, GRANT, REVOKE), mesmo que haja comentários.
- Se for apenas explicação em linguagem natural, nomes de tabelas ou pseudo-código, responda "false".

TEXTO:
${text}`;

  try {
    const response = await ai.models.generateContent({
      model: modelName,
      contents: classifyPrompt,
      config: {
        temperature: 0, // saída determinística para classificação
        maxOutputTokens: 10,
        candidateCount: 1,
      },
    });

    const raw =
      typeof (response as any).text === "string"
        ? (response as any).text
        : String(
            (response as any)?.text ?? (response as any)?.response?.text ?? ""
          );

    const normalized = raw.trim().toLowerCase();
    if (normalized === "true") return true;
    if (normalized === "false") return false;

    // fallback defensivo: checar presença de tokens SQL caso o modelo não segue a instrução
    const looksLikeSql =
      /\b(select|insert|update|delete|create|alter|drop|truncate|with|grant|revoke)\b/i.test(
        text
      );
    return looksLikeSql;
  } catch (e) {
    console.error("Falha ao classificar texto como SQL:", e);
    return false;
  }
}
