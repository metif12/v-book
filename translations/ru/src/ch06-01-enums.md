# Перечисления

Перечисление - это тип с фиксированным набором именованных значений. Оно превращает набор
констант в тип, который может проверить компилятор, поэтому функции, принимающей
`Color`, нельзя передать день недели. У каждого варианта под капотом есть целочисленное
значение, что делает перечисления дешёвыми, хешируемыми и лёгкими для преобразования.

## Объявление перечисления

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

Внутри ветви `match` `.up` означает `Direction.up` - тип уже известен
из сопоставляемого значения. Сокращение работает и в присваиваниях,
когда целевой тип известен (`steps = .left`).

## Значения и преобразование

По умолчанию первый вариант - `0`, а каждый следующий на единицу больше, поэтому
перечисление преобразуется в `int`:

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

После явного значения нумерация продолжается с него:

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b` равно `0` (на единицу больше `-1`), а `d` равно `11` (на единицу больше `10`).

`E.from(n)` идёт в обратную сторону и возвращает результат, потому что не каждое целое
число - вариант:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

`from` завершается ошибкой `invalid value` для числа вне диапазона.

## `str()` и пользовательские имена

`str()` возвращает идентификатор варианта строкой, и `println` использует его:

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

Определение собственного метода `str()` заменяет это умолчание:

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## Базовые целочисленные типы

По умолчанию базовый тип - `int`. `as` выбирает более узкий, что
уменьшает размер значения:

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## Перечисления-флаги

`@[flag]` делает варианты битовыми флагами - значения `1`, `2`, `4`, ... - так что они
комбинируются через `|` и проверяются через `&` или `.has()`:

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

Флаги идеальны для наборов опций, которые передаются одним целым числом.

## Перечисления как ключи словаря

Перечисления хешируемы, поэтому хорошо работают ключами словаря - таблица состояний или
подпись для каждой опции:

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## Глубже

### Значения должны быть уникальными

Два варианта с одинаковым значением - ошибка компиляции:

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

Компилятор предлагает `@[_allow_multiple_values]`, когда дубликаты
намеренны - например, псевдонимы одного состояния, - но используйте это скупо,
потому что `str()` и `from()` могут назвать только один из дубликатов.

### Определено только равенство

`==` и `!=` работают с перечислениями; упорядочивание - нет:

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

Преобразуйте через `int()`, когда нужно сравнить или посчитать.

### Приведение целого числа к перечислению небезопасно

`E.from(n)` проверяется; сырое приведение - нет, и V требует сказать об этом явно:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### Match по перечислению не проверяется на полноту

В отличие от match по суммирующему типу, match по перечислению не обязан покрывать каждый
вариант. Если значение не попадает ни в одну ветвь, результат не определён - часто это нулевое
значение, иногда хуже. Всегда покрывайте каждый вариант или добавляйте `else`.

## Частые ошибки

| Ошибка | Что происходит | Исправление |
|---|---|---|
| Два варианта с одним значением | `` enum value `1` already exists `` | Дайте каждому уникальное значение или включите `@[_allow_multiple_values]` |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | Сравнивайте `int(a) < int(b)` |
| `Color(2)` без `unsafe` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | Используйте `Color.from(2)` |
| Неполный `match` по перечислению | Компилируется; несовпавшие значения дают неопределённый результат | Перечислите каждый вариант или добавьте `else` |
| Ожидание, что `str()` вернёт пользовательскую подпись | Он возвращает идентификатор, пока вы его не переопределите | Определите `fn (e E) str() string` |

## Справочник

| Форма | Значение |
|---|---|
| `enum E { a b c }` | Варианты со значениями `0`, `1`, `2` |
| `enum E { a = 10 b }` | Явные и продолженные значения |
| `enum E as u8` | Более узкий базовый целочисленный тип |
| `@[flag] enum E` | Битовые флаги: `1`, `2`, `4`, ... |
| `E.a` / `.a` | Полный / сокращённый вариант |
| `int(e)` | Базовое целое число |
| `e.str()` | Имя варианта или ваше переопределение |
| `E.from(n)` | `!E` из целого числа |
| `unsafe { E(n) }` | Непроверяемое приведение из целого числа |

## Упражнения

1. Смоделируйте светофор перечислением с методом `next()`, циклически переходящим красный, зелёный, жёлтый.
2. Напишите перечисление дней недели с методом `is_weekend() bool`.
3. Дайте `@[flag]`-перечислению прав значения `read`, `write`, `exec`; скомбинируйте два и проверьте каждое через `has()`.

## Далее

[Суммирующие типы](ch06-02-sum-types.md)
