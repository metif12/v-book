# Привет, V!

Чуть более интересная программа:

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
    println('${name} is a great language.')
}
```
```output
Hello, V!
V is a great language.
```

Сохраните её как `hello.v` и запустите:

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## Интерполяция строк

`${expr}` внутри строки в одинарных кавычках вычисляет выражение и преобразует
его результат в текст:

```v
fn main() {
    a := 42
    b := 3.14
    println('a = ${a}, b = ${b}')
    println('a + 10 = ${a + 10}')
}
```
```output
a = 42, b = 3.14
a + 10 = 52
```

Работает любое выражение, не только имя: арифметика, вызовы функций, доступ к
полям.

Для простой переменной скобки можно опустить:

```v
fn main() {
    name := 'V'
    println('Hello, $name!')
    println('Hello, ${name.to_upper()}!')
}
```
```output
Hello, $name!
Hello, V!
```

`$name` - сокращение для `${name}`; всё более сложное требует скобок.

## Интерполяция преобразует, а `+` - нет

`+` требует, чтобы обе стороны были одного типа, поэтому число нельзя приклеить к
строке:

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

Интерполяция - это решение: она преобразует что угодно:

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## Переменные

`:=` объявляет переменную и инициализирует её. Тип выводится:

```v
fn main() {
    name := 'V'
    version := 0.5
    is_awesome := true
    println('${name} v${version} is awesome: ${is_awesome}')
}
```
```output
V v0.5 is awesome: true
```

Переменные по умолчанию неизменяемы - о `mut` см.
[Переменные и изменяемость](ch03-01-variables.md).

## Интерполяция вызывает `str()`

Для структуры `${value}` использует её метод `str()`, если он есть:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 1, y: 2}
    println('point: ${p}')
}
```
```output
point: (1, 2)
```

Так пользовательские типы красиво печатают себя - см.
[Методы](ch05-02-methods.md).

## Далее

[Глава 2: Создание проекта](ch02-building-a-project.md)
