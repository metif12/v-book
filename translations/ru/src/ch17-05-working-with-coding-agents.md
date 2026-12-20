# Working with Coding Agents

## Общение с агентами программирования: v mcp

V поставляет сервер Model Context Protocol (MCP), который открывает сам компилятор
как инструменты. MCP - это протокол, на котором говорят агенты программирования и
редакторы; сервер - это способ, которым агент задаёт V вопрос вместо догадок.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

Инструменты отвечают на вопросы, на которые может ответить только компилятор: что это
за проект (`v_project_info`), что объявляет файл (`v_symbols`), что находится в позиции
(`v_symbol_at`), где используется символ (`v_references`), сигнатура stdlib
(`v_stdlib_doc`), проходит ли код проверку типов (`v_check`), проходят ли тесты
(`v_test_run`), маршруты veb-приложения (`v_veb_routes`), плюс инструменты форматтера,
переименования и защищённого редактирования (`v_format`, `v_rename_symbol`,
`v_edit_replace`). Парсер и форматтер работают в процессе, поэтому корректно отвечают
про код, который ещё не компилируется; `v_check` запускает компилятор, поэтому его
ответ - тот, который дала бы сборка.

Зарегистрируйте сервер в клиенте, вместо того чтобы править его JSON вручную:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

Клиенты, которые он знает:

| Клиент | Пользовательский файл | Файл проекта | Ключ |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | `settings.json` (Zed) | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

Запись для opencode, как её пишет `v mcp install`, выглядит так:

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

Другие клиенты принимают строку `command` плюс массив `args` вместо одного массива
`command`. Запись называет компилятор, запустивший установщик, по полному пути,
поэтому продолжает работать при изменении `PATH`. Установщик редактирует файл
текстуально: комментарии вокруг записи сохраняются, другие настройки не трогаются, а
невалидный JSON сообщается, а не перезаписывается. Он не пишет ни токен, ни учётные
данные - аутентифицировать нечего.

Полезный цикл, когда сервер подключён:

1. `v_project_info` один раз, чтобы узнать модуль, компилятор и корень.
2. `v_symbols` перед чтением файла; он несёт комментарии документации.
3. `v_check` после каждого изменения; он возвращает файл, строку и столбец.
4. `v_test_run` для поведения - `v_check` не поймает неверный результат.

Сервер также публикует ресурсы: каждый установленный текст справки читается как
`v://help/<topic>`, а встроенные навыки - как `skill://<name>/<path>`.

## Навыки для агентов: v skills

Компилятор также несёт навыки для агентов - короткие наборы инструкций, которые агент
загружает, когда задача им соответствует. Навык - это каталог с точкой входа
`SKILL.md`, та раскладка, которую агенты программирования уже читают.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

Навыки проекта живут в `.agents/skills/<name>/`, а глобальные - в
`~/.agents/skills/<name>/`. Устанавливайте только то, что нужно работе: агент может
держать имена и описания в своём контексте и загружать полный навык по требованию.
Установка записывает то, что она написала, в `origin.json` рядом с каталогами навыков -
так `update` отличает неизменённую старую копию (`stale`) от локально отредактированной
(`edited or unrecorded`). `--force` перезаписывает локальные правки, `--dry-run`
показывает предварительный результат, а `v up -skills` обновляет глобальные навыки
вместе с обновлением V.

## Дружественный к агентам вывод компилятора

Агенту, читающему вывод компилятора, нужна структура, а не фрагмент исходника. Это
контролируют три флага:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` печатает каждую ошибку, предупреждение и замечание как один JSON-объект
на строку в stderr, с `file`, `line`, `col`, `end_line`, `end_col`, `severity` и
`message`. Строки и столбцы начинаются с 1, а столбцы считаются в байтах.

`-agent-errors` подразумевает `-json-errors` и добавляет `error_code` (стабильный код,
например `E_CHECK_UNDEFINED_VAR`), `context_snippet` (проблемная строка исходника),
`explanation`, `suggested_fix`, `doc_url` и `location`. Коды документированы в
`SKILL.md` в корне репозитория V. `-ai-diagnostics` и `-agent-diagnostics`
принимаются как псевдонимы. `v mcp` запрашивает эту форму для `v_check` и
`v_test_run` автоматически, поэтому агент, использующий сервер MCP, получает её без
передачи флага.

Для файла, содержащего `x := y + 1`, где `y` не определена, `-agent-errors` печатает
это (здесь красиво отформатировано; компилятор печатает одной строкой):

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

`-color` и `-nocolor` принудительно включают или выключают ANSI-раскраску; файл журнала
или конвейер хотят `-nocolor`. `-W` превращает предупреждения в ошибки - это нужно
заданию CI. Диагностика идёт в stderr, поэтому stdout остаётся чистым для собственного
вывода программы.

## Next

[Глава 18: Кросс-компиляция и развёртывание](ch18-cross-compilation-and-deployment.md)
