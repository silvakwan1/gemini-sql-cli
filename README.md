# Assistente SQL (Gemini + SQLite + TypeScript)

Ferramenta de linha de comando que:

- Gera uma consulta SQL a partir de uma pergunta em linguagem natural (usando `@google/genai`).
- Extrai apenas o SQL retornado, classifica se é um comando SQL válido e, se for, executa em um banco SQLite local.

## Requisitos

- Node.js 18+ (recomendado 20 LTS)
- Yarn ou npm
- Chave da API do Google (Gemini): `GEMINI_API_KEY`
- Windows: o pacote `better-sqlite3` costuma vir com binários pré-compilados; se houver erro de build, instale as Ferramentas de Build do Visual Studio (ou use Node LTS compatível).

## Instalação e configuração

1. Instale as dependências:

```sh
yarn install
```

2. Crie um arquivo `.env` na raiz com sua chave:

```env
GEMINI_API_KEY=YOUR_API_KEY_HERE
```

## Como funciona

1. Ao iniciar, o app lê `table.sql`, normaliza alguns dialetos para SQLite (ex.: `AUTO_INCREMENT` → `AUTOINCREMENT`, `BOOLEAN` → `INTEGER`, remove `ON UPDATE CURRENT_TIMESTAMP`) e aplica o esquema no arquivo `database.db`.
2. Você faz uma pergunta sobre dados/tabelas; o prompt força a IA a responder no formato:
   - primeira linha: `sql`
   - linhas seguintes: somente a consulta SQL final
3. O código extrai apenas o SQL, classifica com `isSqlCommand` (saída booleana) e:
   - roda o SQL no SQLite se for válido;
   - exibe `console.table` para `SELECT` ou o resumo de alterações para `INSERT/UPDATE/DELETE`.

Arquivos-chave:

- `index.ts`: loop CLI, aplica schema e orquestra a execução.
- `util/prompt.ts`: instruções rígidas para a IA responder só com SQL.
- `util/extractSql.ts`: extrai o SQL puro (sem markdown/"sql").
- `util/isSqlCommand.ts`: classifica se o texto é principalmente SQL.
- `db.ts`: conexão SQLite com `better-sqlite3` (arquivo `database.db`).

## Executar

Windows PowerShell (ou qualquer terminal):

```sh
yarn dev
```

Alternativas:

```sh
npm install ; npx tsx index.ts
```

Siga as instruções no terminal. Para sair, responda `n` ou digite `sair` quando solicitado.

## Banco de dados

- O banco local é `database.db` na raiz do projeto (criado automaticamente).
- O esquema está em `table.sql`. Edite esse arquivo e reinicie o app para reaplicar o schema.
- Para “resetar” o banco, pare o app e apague `database.db` (ele será recriado).

## Uso programático

Você pode reutilizar o classificador de SQL diretamente:

```ts
import { isSqlCommand } from "./util/isSqlCommand";

const ok = await isSqlCommand("SELECT * FROM usuarios;");
console.log(ok); // true
```

## Solução de problemas

- ERRO: `GEMINI_API_KEY não está configurada`: crie o `.env` conforme acima e reinicie.
- Falha ao compilar/instalar `better-sqlite3` no Windows: use Node LTS suportado ou instale as Ferramentas de Build do Visual Studio; alternativamente, tente remover `node_modules` e reinstalar.
- A IA respondeu com texto e não apenas SQL: o código já tenta extrair e classificar; se necessário, repita a pergunta de forma mais direta (ex.: “Selecione todos os usuários cadastrados hoje”).

## Licença

MIT
