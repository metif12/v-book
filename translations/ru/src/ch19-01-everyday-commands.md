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
