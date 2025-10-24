import { GoogleGenAI } from "@google/genai";
const GEMINI_API_KEY = process.env.GEMINI_API_KEY || "";
const ai = new GoogleGenAI({ apiKey: GEMINI_API_KEY });

if (!GEMINI_API_KEY) {
  console.error(
    "ERRO: A variável de ambiente GEMINI_API_KEY não está configurada."
  );
  process.exit(1);
}

export { ai };
