# Working with Coding Agents

## Mit Coding-Agenten sprechen: v mcp

V bringt einen Model-Context-Protocol-(MCP-)Server mit, der den Compiler selbst
als Werkzeuge anbietet. MCP ist das Protokoll, das Coding-Agenten und Editoren
sprechen; der Server ist, wie ein Agent V eine Frage stellt, statt zu raten.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

Die Werkzeuge beantworten Fragen, die nur der Compiler beantworten kann: welches
Projekt das ist (`v_project_info`), was eine Datei deklariert (`v_symbols`), was
an einer Position steht (`v_symbol_at`), wo ein Symbol verwendet wird
(`v_references`), eine stdlib-Signatur (`v_stdlib_doc`), ob Code typcheckt
(`v_check`), ob die Tests durchlaufen (`v_test_run`), die Routen einer
veb-App (`v_veb_routes`), plus Werkzeuge für Formatierer, Umbenennen und
abgesicherte Bearbeitung (`v_format`, `v_rename_symbol`, `v_edit_replace`).
Parser und Formatierer laufen im selben Prozess, sie antworten also korrekt zu
Code, der noch nicht kompiliert; `v_check` führt den Compiler aus, seine Antwort
ist also die, die ein Build geben würde.

Registrieren Sie den Server bei einem Client, statt dessen JSON von Hand zu
bearbeiten:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

Die Clients, die es kennt:

| Client | Benutzerdatei | Projektdatei | Schlüssel |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | Zed's `settings.json` | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

Ein opencode-Eintrag, wie `v mcp install` ihn schreibt, sieht so aus:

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

Die anderen Clients nehmen einen `command`-String plus ein `args`-Array statt
eines `command`-Arrays. Der Eintrag benennt den Compiler, der den Installer
ausgeführt hat, mit vollem Pfad, sodass er weiter funktioniert, wenn sich `PATH`
ändert. Der Installer bearbeitet die Datei textuell: Kommentare um den Eintrag
überleben, andere Einstellungen bleiben unangetastet, und ungültiges JSON wird
gemeldet statt überschrieben. Er schreibt kein Token und keine Zugangsdaten -
es gibt nichts zu authentifizieren.

Eine nützliche Schleife, sobald der Server verbunden ist:

1. `v_project_info` einmal, um Modul, Compiler und Wurzel zu erfahren.
2. `v_symbols` vor dem Lesen einer Datei; es trägt die Doc-Kommentare.
3. `v_check` nach jeder Änderung; es liefert Datei, Zeile und Spalte.
4. `v_test_run` für das Verhalten - `v_check` kann ein falsches Ergebnis nicht
   fangen.

Der Server veröffentlicht außerdem Ressourcen: Jeder installierte Hilfetext ist
als `v://help/<topic>` lesbar, und die gebündelten Skills sind als
`skill://<name>/<path>` lesbar.

## Agent-Skills: v skills

Der Compiler trägt auch Agent-Skills - kurze Anweisungssätze, die ein Agent
lädt, wenn eine Aufgabe zu ihnen passt. Ein Skill ist ein Verzeichnis mit einem
`SKILL.md`-Einstiegspunkt, dem Layout, das Coding-Agenten ohnehin lesen.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

Projekt-Skills liegen in `.agents/skills/<name>/` und globale in
`~/.agents/skills/<name>/`. Installieren Sie nur, was die Arbeit braucht: Ein
Agent kann die Namen und Beschreibungen in seinem Kontext tragen und den
vollständigen Skill bei Bedarf laden. Die Installation hält in `origin.json`
neben den Skill-Verzeichnissen fest, was sie geschrieben hat, so unterscheidet
`update` eine unveränderte alte Kopie (`stale`) von einer lokal bearbeiteten
(`edited or unrecorded`). `--force` überschreibt lokale Änderungen, `--dry-run`
zeigt eine Vorschau, und `v up -skills` frischt die globalen Skills beim
Aktualisieren von V auf.

## Agentenfreundliche Compiler-Ausgabe

Ein Agent, der Compiler-Ausgabe liest, will Struktur, keinen Quelltextauszug.
Drei Flags steuern das:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` gibt jeden Fehler, jede Warnung und jeden Hinweis als ein
JSON-Objekt pro Zeile auf stderr aus, mit `file`, `line`, `col`, `end_line`,
`end_col`, `severity` und `message`. Zeilen und Spalten beginnen bei 1, und
Spalten zählen Bytes.

`-agent-errors` impliziert `-json-errors` und ergänzt `error_code` (einen
stabilen Code wie `E_CHECK_UNDEFINED_VAR`), `context_snippet` (die fehlerhafte
Quellzeile), `explanation`, `suggested_fix`, `doc_url` und `location`. Die Codes
sind in `SKILL.md` im Wurzelverzeichnis des V-Repositories dokumentiert.
`-ai-diagnostics` und `-agent-diagnostics` werden als Aliase akzeptiert.
`v mcp` fordert diese Form für `v_check` und `v_test_run` automatisch an, ein
Agent, der den MCP-Server verwendet, bekommt sie also ohne das Flag.

Für eine Datei mit `x := y + 1`, in der `y` undefiniert ist, gibt
`-agent-errors` dies aus (hier hübsch formatiert; der Compiler gibt es in einer
Zeile aus):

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

`-color` und `-nocolor` erzwingen die ANSI-Färbung an oder aus; eine Log-Datei
oder eine Pipe will `-nocolor`. `-W` verwandelt Warnungen in Fehler, was ein
CI-Job will. Diagnosen gehen auf stderr, stdout bleibt also sauber für die
eigene Ausgabe des Programms.

## Next

[Chapter 18: Cross-Compilation and Deployment](ch18-cross-compilation-and-deployment.md)
