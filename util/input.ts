import readline from "node:readline/promises";
function Input(question: string): Promise<string> {
  const rl = readline.createInterface({
    input: process.stdin,
    output: process.stdout,
  });

  return rl.question(question).finally(() => rl.close());
}

export { Input };
