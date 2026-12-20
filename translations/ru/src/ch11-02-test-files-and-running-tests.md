# Тестовые файлы и запуск тестов

Файл тестов обычно объявляет тот же модуль, что и тестируемый код, поэтому может
вызывать приватные функции:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

Две функции выполняются вокруг всего набора: `testsuite_begin` перед первым
тестом и `testsuite_end` после последнего - место, чтобы открыть общую фикстуру
и снова её закрыть.

Тестовая функция может возвращать ошибку. Если ошибка распространяется из
функции, тест падает, что позволяет тестировать путь сбоя,
не проверяя тип ошибки:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

Папка `testdata` рядом с вашими файлами `_test.v` игнорируется средой запуска тестов,
поэтому в ней можно держать фикстуры: текстовые файлы для разбора, исходники на V, которые
намеренно сломаны, и всё остальное, что нужно прочитать тесту. `@VEXE` содержит
путь к компилятору, поэтому тест может найти инструментальную цепочку, под которой работает:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## Запуск подмножества

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` принимает список glob-шаблонов через запятую. Без подстановочного знака
шаблон совпадает с именем теста точно; `test_add*` совпадает с `test_add` и
`test_add_negative`. Файл `_test.v` без подходящей функции пропускается
целиком.

`-stats` сообщает о каждом тесте по имени, его время и сколько утверждений он сделал:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```
