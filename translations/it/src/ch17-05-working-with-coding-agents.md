# Working with Coding Agents

## Parlare con gli agenti di coding: v mcp

V include un server Model Context Protocol (MCP) che espone il compilatore stesso
come strumenti. MCP è il protocollo che parlano gli agenti di coding e gli editor; il server è
il modo in cui un agente fa una domanda a V invece di indovinare.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

Gli strumenti rispondono a domande che solo il compilatore può rispondere: cos'è questo progetto
(`v_project_info`), cosa dichiara un file (`v_symbols`), cosa c'è in una posizione
(`v_symbol_at`), dove viene usato un simbolo (`v_references`), una firma della stdlib
(`v_stdlib_doc`), se il codice passa il type-check (`v_check`), se i test passano
(`v_test_run`), le route di un'app veb (`v_veb_routes`), più
strumenti di formattazione, rinomina e modifica guardata (`v_format`, `v_rename_symbol`, `v_edit_replace`).
Il parser e il formatter girano nel processo, quindi rispondono correttamente su codice
che non compila ancora; `v_check` esegue il compilatore, quindi la sua risposta è quella
che darebbe una build.

Registra il server con un client invece di modificare il suo JSON a mano:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

I client che conosce:

| Client | File utente | File di progetto | Chiave |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | `settings.json` di Zed | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

Una voce opencode, come la scrive `v mcp install`, appare così:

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

Gli altri client prendono una stringa `command` più un array `args` invece di un unico
array `command`. La voce nomina il compilatore che ha eseguito l'installer, con il suo
percorso completo, così continua a funzionare quando `PATH` cambia. L'installer modifica il file
testualmente: i commenti attorno alla voce sopravvivono, le altre impostazioni restano intatte, e
un JSON invalido viene segnalato invece che riscritto. Non scrive nessun token o
credenziale - non c'è nulla da autenticare.

Un ciclo utile una volta che il server è connesso:

1. `v_project_info` una volta, per conoscere il modulo, il compilatore e la root.
2. `v_symbols` prima di leggere un file; porta i commenti di documentazione.
3. `v_check` dopo ogni modifica; restituisce file, riga e colonna.
4. `v_test_run` per il comportamento - `v_check` non può intercettare un risultato sbagliato.

Il server pubblica anche risorse: ogni testo di help installato è leggibile come
`v://help/<topic>`, e le skill incluse sono leggibili come
`skill://<name>/<path>`.

## Agent skill: v skills

Il compilatore porta anche agent skill - brevi insiemi di istruzioni che un agente
carica quando un compito li richiede. Una skill è una directory con un punto d'ingresso `SKILL.md`,
il layout che gli agenti di coding leggono già.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

Le skill di progetto vivono in `.agents/skills/<name>/` e quelle globali in
`~/.agents/skills/<name>/`. Installa solo ciò che serve al lavoro: un agente può portare
i nomi e le descrizioni nel suo contesto e caricare la skill completa su richiesta.
L'installazione registra ciò che ha scritto in `origin.json` accanto alle directory
delle skill, ed è così che `update` distingue una vecchia copia invariata (`stale`) da una
modificata localmente (`edited or unrecorded`). `--force` sovrascrive le modifiche locali,
`--dry-run` mostra un'anteprima, e `v up -skills` aggiorna le skill globali mentre
aggiorna V.

## Output del compilatore per gli agenti

Un agente che legge l'output del compilatore vuole struttura, non un estratto del sorgente. Tre
flag lo controllano:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` stampa ogni errore, avviso e nota come un oggetto JSON per riga
su stderr, con `file`, `line`, `col`, `end_line`, `end_col`, `severity` e
`message`. Righe e colonne partono da 1 e le colonne contano i byte.

`-agent-errors` implica `-json-errors` e aggiunge `error_code` (un codice stabile come
`E_CHECK_UNDEFINED_VAR`), `context_snippet` (la riga di sorgente incriminata),
`explanation`, `suggested_fix`, `doc_url` e `location`. I codici sono
documentati in `SKILL.md` alla radice del repository V. `-ai-diagnostics` e
`-agent-diagnostics` sono accettati come alias. `v mcp` richiede questa forma per
`v_check` e `v_test_run` automaticamente, quindi un agente che usa il server MCP la ottiene
senza passare il flag.

Per un file contenente `x := y + 1` dove `y` non è definito, `-agent-errors`
stampa questo (formattato qui; il compilatore lo stampa su una riga):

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

`-color` e `-nocolor` forzano l'attivazione o la disattivazione della colorazione ANSI; un file di log o una pipe
vuole `-nocolor`. `-W` trasforma gli avvisi in errori, che è ciò che vuole un job di CI.
Le diagnostiche vanno su stderr, così stdout resta pulito per l'output del programma stesso.

## Next

[Chapter 18: Cross-Compilation and Deployment](ch18-cross-compilation-and-deployment.md)
