# Глава 19: Инструменты

Команда `v` - это инструментальная цепочка, а не просто компилятор. Эта глава
охватывает команды, к которым вы действительно будете прибегать, что каждая делает
и что печатает.

## Основы

### v fmt

Форматирует исходный код V. `v fmt` пишет отформатированный код в стандартный вывод,
поэтому файл меняет `-w`:

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` и `-c` обе проверяют, `-c` из них быстрее, а `-verify` -
точнее. `-w` - то, что нужно при сохранении. Чтобы оставить блок кода
ровно как написано, оберните его в `// vfmt off` и `// vfmt on`.

По умолчанию `v fmt` также мигрирует удалённый модуль `json` на `json2`; передайте
`-no-migrate-json2`, чтобы не трогать импорты.

### v vet

Сообщает о подозрительных конструкциях в коде. Он про корректность и форму, а не
про компиляцию, поэтому запускайте его перед `v test`:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

Он также отмечает стилистические огрехи вроде отступов пробелами, что делает его дешёвой
второй парой глаз на файл, ещё не прошедший `v fmt`.

### v test

Запускает файлы `_test.v` каталога или файла:

```bash
v test .
v test mymodule/mymodule_test.v
```

Функции `test_` вызываются автоматически, а `assert` внутри них записывает
сбой с его местоположением.

#### Запуск конкретного теста

`-run-only` принимает glob-шаблон, и запускаются только подходящие функции `test_`.
Файл без подходящей функции пропускается:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Glob поддерживает `*` и `?` - это не регулярные выражения. Опечатка в
шаблоне не совпадает ни с чем, а V всё равно сообщает об успехе, поэтому проверяйте итог.

#### Больше опций тестирования

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

Генерирует документацию модуля из его комментариев документации. Модуль
называют, а не указывают на него:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` отрисовывает документацию всех модулей стандартной библиотеки
сразу. `-all` включает приватные объявления, `-os cross` документирует символы
каждой платформы, а `-check-examples` компилирует примеры из комментариев
документации, не запуская их.

## Глубже

### Чтение кода через компилятор

Три команды отвечают на вопросы о кодовой базе, не читая каждый файл:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` без `-p` пишет `site/main.json` вместо печати. `v where`
принимает вид (`fn`, `struct`, `method`, `enum`, `const`, ...) и имя и
ищет также в vlib, если `-mod main` не ограничит его проектом. `v mod why`
печатает по модулю на строку, от проекта вниз к тому, о котором вы спросили;
для модуля, который никто не импортирует, он так и говорит - и это тот случай, с которым стоит что-то делать.

### Покрытие

Покрытие - процесс из двух шагов: скомпилировать с `-coverage`, запустить, затем прочитать
счётчики.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Удаляйте каталог покрытия между запусками: счётчики дописываются, поэтому
устаревший сообщает покрытие, которого больше нет. Иногда нужен `-no-skip-unused`,
чтобы функции, достижимые только через рефлексию, компилировались и учитывались.

### Уменьшение ошибки компилятора

`v reduce` минимизирует падающую программу до самого маленького исходника, который всё ещё
воспроизводит ошибку:

```bash
v reduce -m 'unknown function' bad.v
```

Без `-m` он ищет только ошибку компиляции C, поэтому ошибке проверяющего нужен
переданный текст. Результат попадает в `rpdc_<file>.v` в текущей папке.
Соедините его с `v bug`, который открывает предзаполненный issue на GitHub, - так отчёт
несёт минимальный воспроизводимый пример вместо файла, который вы случайно редактировали.

### Гигиена проекта

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` завершается с ненулевым кодом, когда документации не хватает, - это
форма для CI. `v check-md` компилирует примеры V в markdown-файле - та же идея,
что и у собственного `tools/code_check.vsh` этой книги, - и сообщает о блоках, которые сломаны
или не отформатированы. `v bump` находит первую строку, похожую на версию, в `v.mod` (или в
названных вами файлах) и увеличивает её.

### Встраивание файлов

`v bin2v` превращает произвольные файлы в константы V, поэтому программа может нести свои
изображения и шрифты вместо чтения их с диска:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

Сгенерированный файл содержит `logo_png` и `logo_png_len` (приватные константы, поэтому
генерируйте его в модуль, который их использует). Без `-w` исходник идёт в
stdout. Для одного файла `$embed_file('logo.png')` делает то же во время компиляции.

### Замер времени и повторение

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` - ответ, когда вы гадаете, какая из двух команд на самом деле
дешевле. `v repeat` запускает команду несколько раз и сообщает среднее и разброс,
с `-w` прогревочными запусками, `-s` сериями и пределами регрессии `-m`/`-f` для CI.
`v retry` - для нестабильных сетевых вызовов или занятого порта; `-r` и `-t` меняют его
пределы, а `--` перед командой не даёт её собственным флагам попасть в разбор V.

### Общение с агентами программирования: v mcp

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

### Навыки для агентов: v skills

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

### Дружественный к агентам вывод компилятора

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

### Проверка сборки

`-check` - это флаг сборки: он сканирует, разбирает и проверяет каждую функцию, не
производя бинарник.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

Это быстрый ответ на «это всё ещё компилируется?», и именно его редактор
запускает при сохранении. Он не ловит ошибки, которые появляются только при C-компиляции или
линковке - для этого нужна настоящая сборка.

### Кросс-компиляция

V может компилировать код для других операционных систем и архитектур с одной
машины:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Кросс-компиляция и развёртывание](ch21-cross-compilation-and-deployment.md)
охватывают продакшен-сборки и релизный конвейер.

### Профилирование

Профилирование - это флаг сборки, а не команда. `-profile` инструментирует
программу, пишет профиль при выходе, а `-prof` - более короткое написание:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

В отчёте пять столбцов: число вызовов, общее время, собственное время, среднее
время и имя функции. Именно столбец собственного времени показывает, где
программа на самом деле проводит время, и по нему стоит сортировать:

```bash
sort -n -k3 profile.txt | tail
```

Полезные дополнения:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

Для быстрого замера часто достаточно секундомера внутри программы -
[Производительность и бенчмаркинг](ch22-performance-and-benchmarking.md) содержит этот
шаблон.

### Диагностика: v doctor и v env

`v doctor` печатает детали, нужные отчёту об ошибке: версию компилятора,
состояние git, окружение и найденную инструментальную цепочку C. Он также отмечает `vlib`,
не принадлежащий исполняемому файлу `v`, или копию репозитория не на том
коммите, из которого собран V.

```bash
v doctor
```

`v env` печатает настройки, которые использует компилятор, по одной на строку, со значением,
на которое V откатился бы, если переменная не задана, - `VEXE`, `VROOT`, `VOS`,
`VARCH`, `VMODULES`, `VTMP`. Одно имя даёт только его значение, что нужно подстановке
в оболочке, а `-json` даёт все сразу одним объектом:

```bash
v env
v env VMODULES
v env -json
```

### Не отставать: v up и v clean

`v up` обновляет компилятор V из GitHub, затем проверяет встроенный TinyCC на
обновления и чистит устаревшие кэши, когда что-то изменилось:

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

Сборка оставляет исполняемый файл рядом с исходниками, с именем по ним. `v clean`
удаляет ровно это имя и ничего больше:

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

Сборки по умолчанию кэшируются по модулям: неизменённые модули переиспользуют
разобранные объявления и нативные объекты, поэтому вторая сборка проекта намного
быстрее. `-nocache` отключает это для одной сборки, а `v wipe-cache` удаляет кэш,
когда вы подозреваете, что он устарел. (Старый флаг `-usecache` исчез: кэширование
просто включено.)

## Пакеты и инструменты

Модули устанавливаются из [VPM](https://vpm.url4e.com) в `~/.vmodules`:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

Разрешённые для проекта зависимости записываются в `v.mod.lock`, и
`v install --locked` отказывается разрешать их иначе.

`v link` создаёт символическую ссылку из текущего проекта в `~/.vmodules` - так вы
разрабатываете модуль и используете его одновременно. `v unlink` это отменяет.

`v tool NAME` собирает и запускает модуль-инструмент по имени так, как его разрешил бы
импорт - без пути, который нужно помнить:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## Частые ошибки

| Ошибка | Что происходит | Исправление |
|---|---|---|
| Запуск `v fmt` с ожиданием, что файл изменится | Отформатированный код печатается | Используйте `v fmt -w` |
| `v fmt -c` как единственная проверка CI | Быстрее, но менее точна, чем `-verify` | Используйте `-verify` в CI |
| Опечатка в `-run-only` | Ничего не совпадает, а V сообщает об успехе с 0 тестов | Проверьте шаблон и итог |
| Ожидание, что `v -check` поймает ошибки C | Разбирается и проверяется только код V | Сделайте и настоящую сборку |
| `v up` внутри CI-конвейера | Он меняет компилятор под сборкой | Закрепите версию |
| `v doctor` считается необязательным в отчёте об ошибке | Он несёт предупреждения о несоответствии vlib/компилятора | Вставьте его целиком |
| Запуск `v watch` в скрипте | Он продолжает работать и перезапускается на каждое изменение | Запускайте его в терминале |
| Повторное использование каталога покрытия | Счётчики дописываются, поэтому отчёт устарел | Удаляйте его между запусками |
| Разбор цветных диагностик в скрипте | ANSI-экранирование загрязняет текст | `-nocolor` или `-json-errors` для структуры |
| Ожидание, что `v mcp install` потребует токен | Запись называет компилятор и больше ничего | Настраивать нечего |

## Справочник

| Команда | На что отвечает |
|---|---|
| `v fmt` | Исходник отформатирован? (`-w`, `-diff`, `-l`, `-verify`, `-c`) |
| `v vet` | Ничего не выглядит подозрительным? (`-W`, `-F`, `-I`, `-r`, `-p`) |
| `v test` | Тесты проходят? (`-run-only`, `-stats`, `VTEST_ONLY`) |
| `v doc` | Что документирует этот модуль? (`-all`, `-f`, `-o`, `-os cross`) |
| `v ast` | Какова форма этого файла? (`-p` для JSON в stdout) |
| `v where` | Где объявлен этот символ? (`-mod`, `-dir`, `-vis`) |
| `v mod why` | Что импортирует этот модуль? |
| `v reduce` | Каков наименьший исходник, который всё ещё падает? |
| `v cover` | Что выполнил прогон тестов? (`-H`, `--uncovered`, `--lcov`) |
| `v missdoc` | Каким публичным функциям не хватает комментария? (`-p`, `--verify`) |
| `v check-md` | Компилируются ли блоки V в этом Markdown? |
| `v bump` | Сдвинуть версию в `v.mod` вперёд (`--patch`, `--minor`, `--major`) |
| `v bin2v` | Встроить эти файлы как константы V |
| `v time`, `v repeat`, `v retry` | Сколько это занимает и нестабильно ли? |
| `v mcp` | Как агент программирования общается с этим компилятором? (`serve`, `tools`, `install`) |
| `v skills` | Какие навыки агентов поставляет этот компилятор? (`list`, `add`, `update`, `remove`, `path`) |
| `v -check` | Код V всё ещё компилируется? |
| `v -json-errors`, `v -agent-errors` | Может ли инструмент прочитать диагностику как JSON? (форма агента подразумевает форму JSON) |
| `v -color`, `v -nocolor` | Должна ли диагностика сохранять ANSI-цвета? |
| `v -profile` | Где программа проводит время? |
| `v doctor`, `v env` | Что делает эта установка? |
| `v up`, `v clean` | Обновить компилятор, убрать остатки сборки |
| `v install`, `v list`, `v outdated`, `v update`, `v upgrade`, `v remove` | Управление пакетами |
| `v link`, `v unlink` | Использовать локальную копию как установленный модуль |
| `v tool` | Запустить модуль-инструмент по имени |

## Упражнения

1. Запустите `v fmt -l .` в проекте, отформатируйте один из перечисленных файлов через `-w` и убедитесь, что он исчез из списка.
2. Добавьте две функции `test_`, сделайте одну падающей и запустите только другую через `-run-only`.
3. Скомпилируйте крошечную программу с `-profile profile.txt`, затем отсортируйте отчёт по собственному времени и назовите самую медленную функцию.

## Далее

[Глава 20: Финальный проект: веб-приложение](ch20-final-project.md)
