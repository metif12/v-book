# Как написать тест

Тест живёт в файле, имя которого оканчивается на `_test.v`, в функции, имя которой
начинается с `test_`:

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Запустите файл или каталог:

```bash
v math_test.v
v test .
```

Файл `_test.v` компилируется как собственная программа, поэтому никак не влияет на
обычную сборку. `v test .` обходит дерево каталогов и запускает каждый
файл `_test.v` ниже него.

## Что печатает assert

`assert` проверяет, что его выражение истинно, и при неудаче программа
прерывается. Значения по обе стороны сравнения печатаются, поэтому неожиданное
значение называет себя само:

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

Это проходит. Упавший assert сообщает выражение, оба значения и ваше
сообщение. Для `assert i < 1, 'assertion failed for i: ${i}'` при `i = 1`:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

Сообщение - любое строковое выражение, поэтому оно может интерполировать переменную цикла.
