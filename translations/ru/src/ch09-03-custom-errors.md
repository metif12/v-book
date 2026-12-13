# Пользовательские ошибки

Тип ошибки в V - это интерфейс `IError`: ошибкой является всё, у чего есть `msg() string` и
`code() int`. Библиотека может вернуть структурированную ошибку, несущую
данные вместо предложения, и вызывающий решает, что означает конкретный сбой,
не разбирая сообщение.

## Основы

Любой тип, реализующий оба метода, является ошибкой:

```v
struct ValidationError {
    field   string
    message string
}

fn (e ValidationError) msg() string {
    return 'invalid ${e.field}: ${e.message}'
}

fn (e ValidationError) code() int {
    return 100
}

fn validate_age(age int) ! {
    if age < 0 {
        return ValidationError{
            field:   'age'
            message: 'must not be negative'
        }
    }
}

fn main() {
    validate_age(-1) or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
100: invalid age: must not be negative
```

Функция, которая может упасть, возвращает result: `!` для result без значения
успеха или `!T` для result, который его несёт.

## Чтение данных ошибки

Пользовательская ошибка - это обычное значение структуры, возвращённое из функции `!`.
Поскольку это структура, вызывающий может читать её поля после проверки типа:

```v
struct RangeError {
    value int
    max   int
}

fn (e RangeError) msg() string {
    return '${e.value} is above ${e.max}'
}

fn (e RangeError) code() int {
    return 422
}

fn check(n int) !int {
    if n > 10 {
        return RangeError{
            value: n
            max:   10
        }
    }
    return n
}

fn main() {
    check(12) or {
        if err is RangeError {
            println('bad value: ${err.value}, max ${err.max}')
        }
    }
}
```
```output
bad value: 12, max 10
```

`err is RangeError` проверяет динамический тип и сужает `err` до него внутри
ветви.

## Сопоставление по типу ошибки

`match` - это многоходовая версия `is`:

```v
struct NotFoundError {
    key string
}

fn (e NotFoundError) msg() string {
    return 'missing ${e.key}'
}

fn (e NotFoundError) code() int {
    return 300
}

struct LockedError {
    until i64
}

fn (e LockedError) msg() string {
    return 'locked until ${e.until}'
}

fn (e LockedError) code() int {
    return 301
}

fn lookup(k string) !string {
    if k == 'locked' {
        return LockedError{until: 5}
    }
    return NotFoundError{
        key: k
    }
}

fn main() {
    lookup('cache') or {
        match err {
            NotFoundError {
                println('missing ${err.key}')
            }
            LockedError {
                println('locked until ${err.until}')
            }
            else {
                println(err.msg())
            }
        }
    }
}
```
```output
missing cache
```

В отличие от `match` по суммирующему типу, компилятор не знает каждый тип ошибки,
который может вернуть функция, - `err` это интерфейс `IError`. `match` без `else`
молча ничего не делает для несовпавшей ошибки, поэтому всегда пишите `else`:

```v
struct AError {
    x int
}

fn (e AError) msg() string {
    return 'A'
}

fn (e AError) code() int {
    return 1
}

struct BError {
    y string
}

fn (e BError) msg() string {
    return 'B'
}

fn (e BError) code() int {
    return 2
}

fn make(n int) !int {
    if n == 0 {
        return AError{x: 1}
    }
    return BError{y: 'b'}
}

fn main() {
    make(1) or {
        match err {
            AError {
                println('A ${err.x}')
            }
        }
        println('after match')
    }
}
```
```output
after match
```

Печатается только `after match`: `BError` не совпал ни с одной ветвью, и об ошибке
ничего не сообщено.

## Распространение пользовательской ошибки

`or { return err }` передаёт ошибку без изменений, включая тип:

```v
struct MenuError {
    missing string
}

fn (e MenuError) msg() string {
    return 'no such dish: ${e.missing}'
}

fn (e MenuError) code() int {
    return 200
}

fn order(dish string) !string {
    if dish == 'pizza' {
        return 'one pizza'
    }
    return MenuError{
        missing: dish
    }
}

fn order_for_table(table string, dish string) !string {
    ordered := order(dish) or { return err }
    return 'table ${table}: ${ordered}'
}

fn main() {
    ok := order_for_table('4', 'pizza') or { 'failed' }
    bad := order_for_table('4', 'soup') or { err.msg() }
    println('${ok} / ${bad}')
}
```
```output
table 4: one pizza / no such dish: soup
```

## Глубже

**`code()` обязателен.** Структура только с `msg()` не является ошибкой. Приведение
её к `IError` даёт точное сообщение - «`M` doesn't implement method `code` of
interface `IError`» - а возврат из функции `!T` говорит лишь, что её
нельзя использовать как тип результата. Встраивание пустой структуры `Error` даёт
`code()` равный 0:

```v
struct ParseError {
    Error
    text string
}

fn (e ParseError) msg() string {
    return 'cannot parse "${e.text}"'
}

fn parse(s string) !int {
    if s == '' {
        return ParseError{text: s}
    }
    return s.int()
}

fn main() {
    parse('') or {
        println('${err.msg()} code=${err.code()}')
    }
}
```
```output
cannot parse "" code=0
```

**`str()` - это не `msg()`.** `IError.str()` возвращает сообщение и дописывает
код, когда он положительный:

```v
struct QuotaError {
    used int
}

fn (e QuotaError) msg() string {
    return 'quota exceeded'
}

fn (e QuotaError) code() int {
    return 429
}

fn upload() !int {
    return QuotaError{
        used: 10
    }
}

fn main() {
    upload() or {
        println('msg: ${err.msg()}')
        println('str: ${err.str()}')
    }
}
```
```output
msg: quota exceeded
str: quota exceeded; code: 429
```

**`error()` возвращает `MessageError`, а не пустой `Error`.**
У `error('plain')` код 0, и `err is Error` для неё ложно:

```v
fn main() {
    e := error('plain')
    println(e.msg())
    println(e.code())
    println(e is Error)
}
```
```output
plain
0
false
```

**Ошибка может нести перечисление.** Код может выводиться из поля - так
числовой код и структурированные данные остаются согласованными:

```v
enum Stage {
    parse
    validate
}

struct PipelineError {
    stage Stage
    text  string
}

fn (e PipelineError) msg() string {
    return '${e.stage}: ${e.text}'
}

fn (e PipelineError) code() int {
    return int(e.stage) + 1
}

fn run(s string) !int {
    if s == '' {
        return PipelineError{
            stage: .parse
            text:  'empty input'
        }
    }
    return 1
}

fn main() {
    run('') or {
        println('${err.code()}: ${err.msg()}')
        if err is PipelineError {
            println('stage=${err.stage}')
        }
    }
}
```
```output
1: parse: empty input
stage=parse
```

## Частые ошибки

| Ошибка | Что происходит | Исправление |
|---|---|---|
| Структура только с `msg()` | Ошибка компиляции: она не реализует `code()` | Добавьте `code()` или встройте `Error` |
| `match err` без `else` | Несовпавшие ошибки молча игнорируются | Всегда добавляйте `else` |
| `err` трактуется как конкретный тип | Это `IError` | Используйте `err is T` или `match` |
| Данные сведены к `error('...')` | Структура потеряна | Верните структуру |
| Ожидание, что `str()` равен `msg()` | `str()` дописывает код | Используйте `msg()` |

## Справочник

| Форма | Значение |
|---|---|
| `IError` | Интерфейс ошибки: `msg() string`, `code() int` |
| `error('message')` | `MessageError` с кодом 0 |
| `error_with_code('message', code)` | `MessageError` с кодом |
| `err.msg()`, `err.code()`, `err.str()` | Сообщение, код и форма отображения ошибки |
| `err is T` | Проверка типа; внутри ветви `err` имеет тип `T` |
| `match err { T { } else { } }` | Диспетчеризация по типу ошибки |
| `struct E { Error }` | Наследует `code()` по умолчанию |

## Упражнения

1. Напишите `ConfigError`, несущую путь отсутствующего файла конфигурации, и
   возвращайте её из функции `load_config(path string) !`.
2. Напишите `fn safe_div(a int, b int) ?int` и два места вызова: одно
   распространяет, другое подставляет значение по умолчанию.
3. Превратите функцию `!string` в `?string` и отметьте, что меняется в
   каждом месте вызова.
