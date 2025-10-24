import "dotenv/config";
import { getSchema } from "./util/getSchema.js";
import { Input } from "./util/input.js";
import { generateContent } from "./generateContent.js";
import { db } from "./db.js";

const schemaApplied = (await getSchema().catch(() => " ")) ?? " ";

async function main() {
  console.log("=== ASSISTENTE SQL COM GEMINI ===");
  console.log("Digite 'sair' para encerrar o programa");
  console.log("=====================================\n");

  try {
    while (true) {
      await generateContent(schemaApplied);

      const continuar = await Input(
        "\nDeseja fazer outra pergunta sobre SQL? (s/n): "
      );

      if (
        continuar.toLowerCase() === "n" ||
        continuar.toLowerCase() === "sair"
      ) {
        console.log("Encerrando o assistente SQL...");
        db.close();
        break;
      }

      console.log("\n" + "=".repeat(50) + "\n");
    }
    return;
  } catch (error) {
    console.error("Ocorreu um erro:", error);
  }
}

main();
