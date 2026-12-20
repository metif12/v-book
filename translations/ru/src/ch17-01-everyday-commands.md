# Повседневные команды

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

## v vet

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

## v test

Запускает файлы `_test.v` каталога или файла:

```bash
v test .
v test mymodule/mymodule_test.v
```

Функции `test_` вызываются автоматически, а `assert` внутри них записывает
сбой с его местоположением.

### Запуск конкретного теста

`-run-only` принимает glob-шаблон, и запускаются только подходящие функции `test_`.
Файл без подходящей функции пропускается:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Glob поддерживает `*` и `?` - это не регулярные выражения. Опечатка в
шаблоне не совпадает ни с чем, а V всё равно сообщает об успехе, поэтому проверяйте итог.

### Больше опций тестирования

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

#### Не отставать: v up и v clean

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

## v doc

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
## Чтение кода через компилятор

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

## Гигиена проекта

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

## Встраивание файлов

`v bin2v` превращает произвольные файлы в константы V, поэтому программа может нести свои
изображения и шрифты вместо чтения их с диска:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

Сгенерированный файл содержит `logo_png` и `logo_png_len` (приватные константы, поэтому
генерируйте его в модуль, который их использует). Без `-w` исходник идёт в
stdout. Для одного файла `$embed_file('logo.png')` делает то же во время компиляции.

## Проверка сборки

`-check` - это флаг сборки: он сканирует, разбирает и проверяет каждую функцию, не
производя бинарник.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

Это быстрый ответ на «это всё ещё компилируется?», и именно его редактор
запускает при сохранении. Он не ловит ошибки, которые появляются только при C-компиляции или
линковке - для этого нужна настоящая сборка.

## Кросс-компиляция

V может компилировать код для других операционных систем и архитектур с одной
машины:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Кросс-компиляция и развёртывание](ch18-cross-compilation-and-deployment.md)
охватывают продакшен-сборки и релизный конвейер.

