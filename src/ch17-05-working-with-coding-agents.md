# Working with Coding Agents

## Talking to coding agents: v mcp

V ships a Model Context Protocol (MCP) server that exposes the compiler itself
as tools. MCP is the protocol coding agents and editors speak; the server is how
an agent asks V a question instead of guessing.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

The tools answer questions only the compiler can answer: what project this is
(`v_project_info`), what a file declares (`v_symbols`), what is at a position
(`v_symbol_at`), where a symbol is used (`v_references`), a stdlib signature
(`v_stdlib_doc`), whether code type-checks (`v_check`), whether the tests pass
(`v_test_run`), a veb app's routes (`v_veb_routes`), plus formatter, rename and
guarded-edit tools (`v_format`, `v_rename_symbol`, `v_edit_replace`).
The parser and formatter run in process, so they answer correctly about code
that does not compile yet; `v_check` runs the compiler, so its answer is the one
a build would give.

Register the server with a client instead of editing its JSON by hand:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

The clients it knows:

| Client | User file | Project file | Key |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | Zed's `settings.json` | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

An opencode entry, as `v mcp install` writes it, looks like this:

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

The other clients take a `command` string plus an `args` array instead of one
`command` array. The entry names the compiler that ran the installer, by its
full path, so it keeps working when `PATH` changes. The installer edits the file
textually: comments around the entry survive, other settings are untouched, and
invalid JSON is reported rather than rewritten. It writes no token or
credential - there is nothing to authenticate.

A useful loop once the server is connected:

1. `v_project_info` once, to learn the module, the compiler and the root.
2. `v_symbols` before reading a file; it carries the doc comments.
3. `v_check` after each change; it returns file, line and column.
4. `v_test_run` for behaviour - `v_check` cannot catch a wrong result.

The server also publishes resources: every installed help text is readable as
`v://help/<topic>`, and the bundled skills are readable as
`skill://<name>/<path>`.

## Agent skills: v skills

The compiler also carries agent skills - short instruction sets that an agent
loads when a task matches them. A skill is a directory with a `SKILL.md` entry
point, the layout coding agents already read.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

Project skills live in `.agents/skills/<name>/` and global ones in
`~/.agents/skills/<name>/`. Install only what the work needs: an agent can carry
the names and descriptions in its context and load the full skill on demand.
Installation records what it wrote in `origin.json` beside the skill
directories, which is how `update` tells an unchanged old copy (`stale`) from a
locally edited one (`edited or unrecorded`). `--force` overwrites local edits,
`--dry-run` previews, and `v up -skills` refreshes the global skills while
updating V.

## Agent-friendly compiler output

An agent reading compiler output wants structure, not a source excerpt. Three
flags control that:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` prints each error, warning and notice as one JSON object per line
on stderr, with `file`, `line`, `col`, `end_line`, `end_col`, `severity` and
`message`. Lines and columns start at 1 and columns count bytes.

`-agent-errors` implies `-json-errors` and adds `error_code` (a stable code such
as `E_CHECK_UNDEFINED_VAR`), `context_snippet` (the offending source line),
`explanation`, `suggested_fix`, `doc_url` and `location`. The codes are
documented in `SKILL.md` at the root of the V repository. `-ai-diagnostics` and
`-agent-diagnostics` are accepted as aliases. `v mcp` requests this form for
`v_check` and `v_test_run` automatically, so an agent using the MCP server gets
it without passing the flag.

For a file containing `x := y + 1` where `y` is undefined, `-agent-errors`
prints this (pretty-printed here; the compiler prints it on one line):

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

`-color` and `-nocolor` force the ANSI colouring on or off; a log file or a pipe
wants `-nocolor`. `-W` turns warnings into errors, which is what a CI job wants.
Diagnostics go to stderr, so stdout stays clean for the program's own output.

## Next

[Chapter 18: Cross-Compilation and Deployment](ch18-cross-compilation-and-deployment.md)
