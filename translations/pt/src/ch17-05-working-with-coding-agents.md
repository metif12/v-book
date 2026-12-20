# Working with Coding Agents

## Conversando com agentes de código: v mcp

V traz um servidor Model Context Protocol (MCP) que expõe o próprio compilador
como ferramentas. MCP é o protocolo que agentes de código e editores falam; o servidor é como
um agente pergunta algo a V em vez de adivinhar.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

As ferramentas respondem perguntas que só o compilador responde: que projeto é este
(`v_project_info`), o que um arquivo declara (`v_symbols`), o que está em uma posição
(`v_symbol_at`), onde um símbolo é usado (`v_references`), uma assinatura da stdlib
(`v_stdlib_doc`), se o código passa na checagem de tipos (`v_check`), se os testes passam
(`v_test_run`), as rotas de um app veb (`v_veb_routes`), mais ferramentas de formatador,
rename e edição protegida (`v_format`, `v_rename_symbol`, `v_edit_replace`).
O parser e o formatador rodam no processo, então respondem corretamente sobre código
que ainda não compila; `v_check` executa o compilador, então sua resposta é a que
um build daria.

Registre o servidor em um cliente em vez de editar o JSON dele à mão:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

Os clientes que ele conhece:

| Cliente | Arquivo de usuário | Arquivo de projeto | Chave |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | `settings.json` do Zed | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

Uma entrada do opencode, como `v mcp install` a escreve, parece com isto:

```json
{
  "mcp": {
    "v": {
      "command": ["C:\\Users\\you\\v\\v.exe", "mcp", "serve"],
      "type": "local",
      "enabled": true
    }
  }
}
```

Os outros clientes usam uma string `command` mais um array `args` em vez de um
único array `command`. A entrada nomeia o compilador que rodou o instalador, pelo
caminho completo, então continua funcionando quando o `PATH` muda. O instalador edita o arquivo
textualmente: comentários ao redor da entrada sobrevivem, outras configurações ficam intactas, e
JSON inválido é reportado em vez de reescrito. Ele não escreve token nem
credencial - não há nada para autenticar.

Um ciclo útil uma vez que o servidor está conectado:

1. `v_project_info` uma vez, para aprender o módulo, o compilador e a raiz.
2. `v_symbols` antes de ler um arquivo; ele carrega os comentários de documentação.
3. `v_check` depois de cada mudança; ele retorna arquivo, linha e coluna.
4. `v_test_run` para comportamento - `v_check` não pega um resultado errado.

O servidor também publica recursos: todo texto de ajuda instalado é legível como
`v://help/<topic>`, e as skills embutidas são legíveis como
`skill://<name>/<path>`.

## Skills de agente: v skills

O compilador também carrega skills de agente - conjuntos curtos de instruções que um agente
carrega quando uma tarefa casa com elas. Uma skill é um diretório com um ponto de entrada
`SKILL.md`, o layout que agentes de código já leem.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

Skills de projeto ficam em `.agents/skills/<name>/` e as globais em
`~/.agents/skills/<name>/`. Instale só o que o trabalho precisa: um agente pode carregar
os nomes e descrições no seu contexto e carregar a skill completa sob demanda.
A instalação registra o que escreveu em `origin.json` ao lado dos diretórios de skills,
que é como `update` distingue uma cópia antiga inalterada (`stale`) de uma
editada localmente (`edited or unrecorded`). `--force` sobrescreve edições locais,
`--dry-run` mostra uma prévia, e `v up -skills` atualiza as skills globais enquanto
atualiza o V.

## Saída do compilador amigável a agentes

Um agente lendo a saída do compilador quer estrutura, não um trecho de código. Três
flags controlam isso:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` imprime cada erro, aviso e notificação como um objeto JSON por linha
no stderr, com `file`, `line`, `col`, `end_line`, `end_col`, `severity` e
`message`. Linhas e colunas começam em 1 e as colunas contam bytes.

`-agent-errors` implica `-json-errors` e adiciona `error_code` (um código estável
como `E_CHECK_UNDEFINED_VAR`), `context_snippet` (a linha de origem problemática),
`explanation`, `suggested_fix`, `doc_url` e `location`. Os códigos estão
documentados em `SKILL.md` na raiz do repositório V. `-ai-diagnostics` e
`-agent-diagnostics` são aceitos como aliases. `v mcp` pede esta forma para
`v_check` e `v_test_run` automaticamente, então um agente usando o servidor MCP a recebe
sem passar a flag.

Para um arquivo contendo `x := y + 1` onde `y` não está definido, `-agent-errors`
imprime isto (formatado aqui; o compilador o imprime em uma linha):

```json
{
  "file": "main.v",
  "line": 2,
  "col": 7,
  "end_line": 2,
  "end_col": 8,
  "severity": "error",
  "message": "undefined variable: `y`",
  "error_code": "E_CHECK_UNDEFINED_VAR",
  "context_snippet": "\tx := y + 1",
  "explanation": "V requires every variable to be declared before it is used. An identifier that resolves to no declaration in scope is an error.",
  "suggested_fix": "Declare the variable before use, for example `name := value`, or fix the typo in its name.",
  "doc_url": "https://github.com/vlang/v/blob/master/SKILL.md#E_CHECK_UNDEFINED_VAR",
  "location": { "file": "main.v", "line": 2, "column": 7 }
}
```

`-color` e `-nocolor` forçam a coloração ANSI ligada ou desligada; um arquivo de log ou um pipe
quer `-nocolor`. `-W` transforma avisos em erros, que é o que um job de CI quer.
Diagnósticos vão para stderr, então stdout fica limpo para a saída do próprio programa.

## Next

[Capítulo 18: Compilação Cruzada e Implantação](ch18-cross-compilation-and-deployment.md)
