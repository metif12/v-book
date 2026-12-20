# Сопоставление с образцом

`match` - это многоходовое ветвление в V. Он сравнивает значение со списком
образцов, выполняет первую подходящую ветвь и - в отличие от `switch` во многих
языках - является выражением, поэтому вся конструкция может производить значение.
Он работает с числами, строками, рунами, перечислениями, option и суммирующими типами, что делает
его естественным спутником [главы 6](ch06-enums-and-sum-types.md).

## Основы

Каждая ветвь - это образец, за которым следует блок. `else` ловит то, что не совпало ни с одним образцом:

```v
fn grade(n int) string {
    return match n {
        0, 1, 2 { 'low' }
        3...5 { 'mid' }
        6...100 { 'high' }
        else { 'other' }
    }
}

fn main() {
    for n in [0, 4, 6, 101] {
        println('${n}: ${grade(n)}')
    }
}
```
```output
0: low
4: mid
6: high
101: other
```

Запятые перечисляют несколько значений для одной ветви, а `a...b` - это диапазон, включающий границы:
`3...5` совпадает с `3`, `4` и `5`. Ветвь `else` ловит значения, которые не покрыты образцами, -
без неё несовпавший `int` молча даёт нулевое значение.

Та же форма работает со строками, а последнее выражение совпавшей ветви -
значение всего `match`:

```v
fn shell(os_name string) string {
    return match os_name {
        'windows' { 'PowerShell' }
        'linux' { 'bash' }
        else { 'unknown' }
    }
}

fn main() {
    println(shell('windows'))
    println(shell('linux'))
    println(shell('plan9'))
}
```
```output
PowerShell
bash
unknown
```

## Сопоставление по условиям

Сопоставление с `true` превращает `match` в цепочку `if - else if - else`:

```v
fn size(n int) string {
    return match true {
        n > 10 { 'big' }
        n > 3 { 'medium' }
        else { 'small' }
    }
}

fn main() {
    println(size(20))
    println(size(5))
    println(size(1))
}
```
```output
big
medium
small
```

Это идиоматичный способ писать ветви с условиями - одно условие на ветвь,
в порядке приоритета.

## Перечисления

Для перечисления `.variant` - сокращение для `Enum.variant`, и ветви читаются
как конечный автомат:

```v
enum Direction {
    north
    south
    east
    west
}

fn turn(d Direction) string {
    return match d {
        .north { 'turning north' }
        .south { 'turning south' }
        .east { 'turning east' }
        .west { 'turning west' }
    }
}

fn main() {
    println(turn(.north))
    println(turn(.west))
}
```
```output
turning north
turning west
```

## Суммирующие типы

Сопоставление суммирующего типа называет типы вариантов. Внутри ветви значение
сужено до этого типа:

```v
type Shape = Circle | Rect

struct Circle {
    radius f64
}

struct Rect {
    w f64
    h f64
}

fn area(s Shape) f64 {
    return match s {
        Circle {
            c := s
            3.14 * c.radius * c.radius
        }
        Rect { s.w * s.h }
    }
}

fn main() {
    println(area(Circle{radius: 2.0}))
    println(area(Rect{w: 2.0, h: 3.0}))
}
```
```output
12.56
6.0
```

Здесь нет `else`, и компилятор требует, чтобы каждый вариант был
покрыт: пропущенная ветвь - ошибка, и лишний `else` - тоже ошибка.

## Option

Необязательное значение сопоставляется с `none`; всё остальное уходит в `else`:

```v
fn maybe(n int) ?int {
    if n > 0 {
        return n
    }
    return none
}

fn main() {
    o := maybe(3)
    match o {
        none { println('none') }
        else { println('some value') }
    }
    if v := maybe(5) {
        println('unwrapped ${v}')
    } else {
        println('none')
    }
}
```
```output
some value
unwrapped 5
```

Внутри ветви `else` `o` всё ещё `?int` - чтобы использовать значение, разверните его
через `if v := o { ... }` или `or`.

## Глубже

### Диапазоны включают границы и пишутся тремя точками

`1...5` совпадает с `1` по `5`. Исключающая форма `1..5` отвергается:

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

Диапазоны работают с `int` и `rune` (и константами этих типов):

```v
fn classify(c rune) string {
    return match c {
        `a`...`z` { 'lower' }
        `A`...`Z` { 'upper' }
        `0`...`9` { 'digit' }
        else { 'other' }
    }
}

fn main() {
    for c in [`q`, `Q`, `5`, `!`] {
        println('${c} ${classify(c)}')
    }
}
```
```output
q lower
Q upper
5 digit
! other
```

### Match по перечислениям не проверяется, по суммирующим типам - проверяется

`match` по перечислению компилируется, даже когда вариант пропущен. Если этот вариант
появится во время выполнения, выражение даст неопределённый результат - пустую
строку в одном запуске, падение в другом. Всегда перечисляйте каждый вариант или добавляйте
`else`.

`match` по суммирующему типу проверяется во время компиляции, поэтому безопасная привычка из
перечислений там не нужна - а `else` запрещён, как только всё
покрыто.

### Массивы сопоставляются по содержимому

Образцом может быть массив, и он сравнивает элемент за элементом:

```v
fn main() {
    a := [1, 2]
    b := [1, 2]
    match a {
        b { println('same contents') }
        else { println('different') }
    }
    match [1, 2] {
        [1, 3] { println('wrong') }
        [1, 2] { println('right') }
        else { println('else') }
    }
}
```
```output
same contents
right
```

### Что не может быть образцом

- Литералы структур: `Point{x: 1, y: 2}` - синтаксическая ошибка в ветви match.
  Сопоставляйте поле или используйте `if`.
- Значение внутри option: `match o { 5 { ... } }` отвергается с
  `` match expression with Option type only checks against `none` ``. Сначала
  разверните.
- Ветви `ok` / `err` для result: таких образцов в V нет. Обрабатывайте `!T`
  через `or { ... }` или `!`.

## Частые ошибки

| Ошибка | Что происходит | Исправление |
|---|---|---|
| `1..5` в ветви | `` match only supports inclusive (`...`) ranges `` | Напишите `1...5` |
| Пропущен вариант перечисления без `else` | Компилируется; неопределённый результат во время выполнения | Покройте каждый вариант или добавьте `else` |
| Пропущен вариант суммирующего типа | `` match must be exhaustive `` | Добавьте ветвь |
| `else` при полном match по суммирующему типу | `` match expression is exhaustive, `else` is unnecessary `` | Уберите `else` |
| Сопоставление option со значением | `` only checks against `none` `` | Разверните через `if v := o` |
| `ok` / `err` в match | `` undefined ident: `ok` `` | Используйте `or { ... }` или `!` |
| `Point{x: 1}` как образец | `` invalid expression: unexpected token `{` `` | Сопоставляйте `p.x` или используйте `if` |

## Справочник

| Образец | Совпадает с |
|---|---|
| `5` | Точным значением |
| `1, 2` | Любым из нескольких значений |
| `1...5` | Диапазоном, включающим границы |
| `'text'` | Строкой |
| `.variant` | Вариантом перечисления |
| `Type { ... }` | Вариантом суммирующего типа с сужением |
| `none` | Пустым option |
| `else` | Всем, что не совпало выше |
| `match true { cond { ... } }` | Логическими условиями |

## Упражнения

1. Напишите `fn season(month int) string`, используя диапазоны, с `else` для неверных месяцев.
2. Сопоставьте `?string`: печатайте `none` для пустого случая, а иначе разворачивайте значение.
3. Расширьте `Shape` вариантом `Square` и обработайте его и в `area`, и в новом `match` без `else`.

## Далее

[Структуры, перечисления и match](ch06-04-by-example-structs-and-enums.md)
