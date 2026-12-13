# Тип Result

Result - это значение, которое может нести сбой: `!T` - это либо `T`, либо ошибка.
В отличие от исключения, ошибка - обычное значение, возвращённое вызывающему, поэтому
ничего не разматывает стек и ничего не бросается мимо вашего кода. Компилятор
заставляет вас на неё посмотреть.

## Основы

Функция, возвращающая `!T`, возвращает либо значение, либо ошибку:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

Блок `or` выполняется при сбое. Здесь ветвь сбоя печатает и возвращается, поэтому
путь успеха может использовать `n` напрямую.

## Значение ошибки

Внутри блока `or` сбой доступен как `err` - `IError` с сообщением
и числовым кодом:

```v
fn fail() !int {
    return error_with_code('quota exceeded', 429)
}

fn main() {
    fail() or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
429: quota exceeded
```

`error('message')` создаёт ошибку с кодом 0; `error_with_code` задаёт оба.
Ошибки из стандартной библиотеки часто тоже несут код - ошибка `os`
для пропавшего файла имеет код 2.

Реалистичный путь сбоя, с сообщением, которое произвёл парсер:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('4x') or {
        println('Failed to parse: ${err.msg()}')
        -1
    }
    println(n)
}
```
```output
Failed to parse: strconv.atoi: parsing "4x": invalid radix 10 character
-1
```

## Обработка сбоя

Блок `or` может произвести запасное значение:

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

Он также может покинуть функцию: `or { return err }` передаёт сбой
без изменений, а `or { panic(err) }` прерывает выполнение.

Проверка `if` разворачивает при успехе, а в её ветви `else` есть `err`:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn main() {
    if age := check_age(30) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
    if age := check_age(-1) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 30
bad: age cannot be negative
```

## Распространение

`!` после вызова возвращает ошибку вашему вызывающему:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age)!
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    println(enter(-1) or { 'denied' })
}
```
```output
welcome, 30
denied
```

`or { return err }` делает то же самое явно и является идиомой, когда
между ними нужно выполнить код:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age) or { return err }
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    enter(-1) or { println('top: ${err.msg()}') }
}
```
```output
welcome, 30
top: age cannot be negative
```

## Глубже

**Result может не нести значения.** Один `!` означает «может упасть, при успехе
ничего» - форма для валидации или записи:

```v
fn check(ok bool) ! {
    if !ok {
        return error('check failed')
    }
}

fn main() {
    check(true) or { println('unreachable') }
    check(false) or { println('caught ${err.msg()}') }
}
```
```output
caught check failed
```

**Result может нести несколько значений.** `!(int, int)` - это пара или ошибка,
а `or` предоставляет пару:

```v
fn pair(s string) !(int, int) {
    parts := s.split('-')
    if parts.len != 2 {
        return error('need two parts')
    }
    return parts[0].int(), parts[1].int()
}

fn main() {
    a, b := pair('3-4') or { 0, 0 }
    println('${a} ${b}')
    c, d := pair('bad') or { -1, -1 }
    println('${c} ${d}')
}
```
```output
3 4
-1 -1
```

**`main` не может возвращать result.** `fn main() !` - ошибка компиляции: `main`
не может возвращать значения. Обрабатывайте сбой внутри `main`.

**`?` и `!` не взаимозаменяемы.** Использование `?` на вызове result
устарело - компилятор говорит «propagating a Result like an Option is
deprecated, use `r(n)!`». Использование `!` на вызове option - ошибка компиляции («to
propagate a Result, the call must also return a Result type»).

**Каналы могут сообщить о сбое при закрытии.** `ch.close(error('...'))` сохраняет
ошибку в канале; когда буфер опустеет, чтение из него выполнит блок `or`
с этой ошибкой в `err`:

```v
fn main() {
    ch := chan int{cap: 1}
    ch <- 7
    ch.close(error('producer stopped'))
    println(<-ch or { -1 })
    x := <-ch or {
        println('err: ${err.msg()}')
        -2
    }
    println(x)
}
```
```output
7
err: producer stopped
-2
```

## Частые ошибки

| Ошибка | Что происходит | Исправление |
|---|---|---|
| `x := f()`, когда `f` возвращает `!T` | Ошибка компиляции: у вызова должен быть блок `or` или `!` | Добавьте `or { ... }` или `!` |
| Результат отброшен как оператор | Предупреждение: нужен блок `or` или `!` | Обработайте его |
| `r()?` для Result | Ошибка устаревания | `r()!` |
| `o()!` для Option | Ошибка компиляции: вызов должен возвращать Result | `o()?` или `or` |
| `fn main() !` | Ошибка компиляции: `main` не может возвращать значения | Обработайте ошибку в `main` |
| `err` вне `or`/`else` | Неопределённое имя | Перенесите код в блок |
| Блок `or` без значения для вызова `!T` | Ошибка компиляции: блок должен дать `T` | Верните значение или `return`/`panic` |

## Справочник

| Форма | Значение |
|---|---|
| `!T` | `T` или `IError` |
| `!` | Может упасть, без значения успеха |
| `error('message')` | Ошибка с кодом 0 |
| `error_with_code('message', code)` | Ошибка с кодом |
| `x or { fallback }` | Развернуть или использовать запасное значение |
| `x or { return err }` | Развернуть или распространить |
| `x or { panic(err) }` | Развернуть или прервать |
| `x!` | Распространить ошибку (вызывающий возвращает `!T`) |
| `if x := f() { } else { }` | Развернуть; `err` доступен в `else` |
| `err.msg()`, `err.code()` | Сообщение и код ошибки |
| `!(A, B)` | Result с несколькими значениями |

## Упражнения

1. Напишите `safe_div(a int, b int) !int`, возвращающую
   `error('division by zero')`, когда `b == 0`. Обработайте её один раз со значением по умолчанию
   и один раз через `return err`.
2. Напишите функцию `!(int, int)` и деструктурируйте её в блоке `or`.
3. Откройте канал, закройте его с `error('stopped')` и напечатайте сообщение
   из блока `or` при получении.

## Далее

[Пользовательские ошибки](ch09-03-custom-errors.md)
