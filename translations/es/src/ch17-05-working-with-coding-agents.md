# Working with Coding Agents

## Hablar con agentes de código: v mcp

V incluye un servidor Model Context Protocol (MCP) que expone el compilador mismo como herramientas. MCP es el protocolo que hablan los agentes de código y los editores; el servidor es cómo un agente le pregunta a V en lugar de adivinar.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

Las herramientas responden preguntas que solo el compilador puede responder: qué proyecto es este (`v_project_info`), qué declara un archivo (`v_symbols`), qué hay en una posición (`v_symbol_at`), dónde se usa un símbolo (`v_references`), la firma de una función de la biblioteca estándar (`v_stdlib_doc`), si el código pasa la comprobación de tipos (`v_check`), si pasan las pruebas (`v_test_run`), las rutas de una app veb (`v_veb_routes`), más herramientas de formateo, renombrado y edición protegida (`v_format`, `v_rename_symbol`, `v_edit_replace`). El parser y el formateador corren en proceso, así que responden correctamente sobre código que todavía no compila; `v_check` ejecuta el compilador, así que su respuesta es la que daría una compilación.

Registra el servidor en un cliente en lugar de editar su JSON a mano:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

Los clientes que conoce:

| Cliente | Archivo de usuario | Archivo de proyecto | Clave |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | el `settings.json` de Zed | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

Una entrada de opencode, tal como la escribe `v mcp install`, se ve así:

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

Los otros clientes aceptan una cadena `command` más un array `args` en lugar de un único array `command`. La entrada nombra el compilador que ejecutó el instalador, por su ruta completa, así sigue funcionando cuando `PATH` cambia. El instalador edita el archivo textualmente: los comentarios alrededor de la entrada sobreviven, otros ajustes quedan intactos, y un JSON inválido se informa en lugar de reescribirse. No escribe ningún token ni credencial - no hay nada que autenticar.

Un bucle útil una vez conectado el servidor:

1. `v_project_info` una vez, para conocer el módulo, el compilador y la raíz.
2. `v_symbols` antes de leer un archivo; lleva los comentarios de documentación.
3. `v_check` después de cada cambio; devuelve archivo, línea y columna.
4. `v_test_run` para el comportamiento - `v_check` no puede atrapar un resultado incorrecto.

El servidor también publica recursos: cada texto de ayuda instalado es legible como `v://help/<topic>`, y las skills incluidas son legibles como `skill://<name>/<path>`.

## Skills para agentes: v skills

El compilador también lleva skills para agentes - conjuntos cortos de instrucciones que un agente carga cuando una tarea coincide con ellas. Una skill es un directorio con un punto de entrada `SKILL.md`, la disposición que los agentes de código ya leen.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

Las skills de proyecto viven en `.agents/skills/<name>/` y las globales en `~/.agents/skills/<name>/`. Instala solo lo que el trabajo necesite: un agente puede llevar los nombres y descripciones en su contexto y cargar la skill completa cuando haga falta. La instalación registra lo que escribió en `origin.json` junto a los directorios de skills, que es cómo `update` distingue una copia vieja sin cambios (`stale`) de una editada localmente (`edited or unrecorded`). `--force` sobrescribe ediciones locales, `--dry-run` previsualiza, y `v up -skills` refresca las skills globales mientras actualiza V.

## Salida del compilador amigable para agentes

Un agente que lee la salida del compilador quiere estructura, no un extracto del fuente. Tres banderas controlan eso:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` imprime cada error, advertencia y aviso como un objeto JSON por línea en stderr, con `file`, `line`, `col`, `end_line`, `end_col`, `severity` y `message`. Las líneas y columnas empiezan en 1 y las columnas cuentan bytes.

`-agent-errors` implica `-json-errors` y añade `error_code` (un código estable como `E_CHECK_UNDEFINED_VAR`), `context_snippet` (la línea de fuente culpable), `explanation`, `suggested_fix`, `doc_url` y `location`. Los códigos están documentados en `SKILL.md` en la raíz del repositorio de V. `-ai-diagnostics` y `-agent-diagnostics` se aceptan como alias. `v mcp` pide esta forma para `v_check` y `v_test_run` automáticamente, así que un agente que usa el servidor MCP la obtiene sin pasar la bandera.

Para un archivo que contiene `x := y + 1` donde `y` no está definido, `-agent-errors` imprime esto (con formato bonito aquí; el compilador lo imprime en una línea):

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

`-color` y `-nocolor` fuerzan el coloreado ANSI a on u off; un archivo de log o una tubería quiere `-nocolor`. `-W` convierte advertencias en errores, que es lo que quiere un job de CI. Los diagnósticos van a stderr, así que stdout queda limpio para la salida del propio programa.

## Next

[Capítulo 18: Compilación Cruzada y Despliegue](ch18-cross-compilation-and-deployment.md)
