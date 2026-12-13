# Тип Option

Option - это значение, которого может не быть: `?T` - это либо `T`, либо `none`. В V
нет `null`, поэтому «здесь ничего нет» - это тип, который компилятор заставляет вас
обрабатывать. Поиск в словаре, который ничего не нашёл, или поиск без результата, возвращает option.

## Основы

Функция, возвращающая `?T`, возвращает либо значение, либо `none`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { -1 })
    println(half(7) or { -1 })
    println(half(10))
}
```
```output
5
-1
Option(5)
```

Блок `or` выполняется только когда результат `none`, и его последнее выражение -
запасное значение. Прямая печать option показывает обёртку: `Option(5)`.

## Создание option

Любое выражение можно превратить в option приведением, а несколько стандартных
операций уже возвращают его - например, поиск в словаре:

```v
fn main() {
    a := ?int(42)
    b := ?int(none)
    println(a or { 0 })
    println(b or { 8080 })
    m := {
        'v': 1
    }
    println(m['v'] or { 0 })
    println(m['missing'] or { 0 })
}
```
```output
42
8080
1
0
```

Поле структуры тоже может быть необязательным - так конфигурация выражает «не задано»:

```v
struct Config {
mut:
    port ?int
}

fn main() {
    mut c := Config{}
    println(c.port or { 80 })
    c.port = 8080
    println(c.port or { 80 })
    c.port = none
    println(c.port or { 80 })
}
```
```output
80
8080
80
```

## Разворачивание

Четыре формы покрывают большую часть кода. Первая - значение по умолчанию:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { 0 })
    println(half(8) or { panic('no half') })
}
```
```output
5
4
```

Вторая покидает функцию - `or { return }` в `main`, `or { return none }`
в другой функции option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn quarter(n int) ?int {
    h := half(n) or { return none }
    return h / 2
}

fn main() {
    println(quarter(8) or { -1 })
    println(quarter(7) or { -1 })
}
```
```output
2
-1
```

Третья - проверка `if`, которая разворачивает только в ветви успеха:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    if x := half(10) {
        println('half is ${x}')
    } else {
        println('no half')
    }
    if x := half(7) {
        println('half is ${x}')
    } else {
        println('no half')
    }
}
```
```output
half is 5
no half
```

Четвёртая через `?` распространяет `none` вызывающему:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

`?` разрешён только в функции, которая сама возвращает option.

## Глубже

**`or` должен дать значение нужного типа или выйти.** `x or { none }` - ошибка
компиляции: блок должен дать `int`, а не `none`. Пишите `or { return none }`,
когда хотите распространить.

**Option - не логическое значение.** `if x`, где `x` - `?int`, падает с «non-bool
type `?int` used as if condition». Используйте `if x != none`, проверку `if` или `or`.

**`if x != none` разворачивает только внутри ветви.** Снаружи `x` снова option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    if x != none {
        println(x + 1)
    }
    println(x)
}
```
```output
6
Option(5)
```

Первая строка печатает `6`; вторая печатает `Option(5)`, потому что проверка не
изменила переменную.

**`match` тоже не разворачивает.** Ветвь `none` работает, но ветвь `else`
по-прежнему получает option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    match x {
        none { println('none') }
        else { println('some ${x}') }
    }
}
```
```output
some Option(5)
```

Он печатает `some Option(5)`. Когда нужно развёрнутое значение, предпочитайте `or` или проверку `if`.

**Option сравниваются по значению.** `==` и `!=` работают между двумя option
одного типа и с `none`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    a := half(10)
    b := half(10)
    c := half(8)
    println(a == b)
    println(a == c)
    println(a == none)
}
```
```output
true
false
false
```

**`?` и `!` не взаимозаменяемы.** `?` распространяет только option; на вызове
result он устарел («propagating a Result like an Option is
deprecated, use `r(n)!`»). `!` на вызове option - ошибка компиляции.

## Частые ошибки

| Ошибка | Что происходит | Исправление |
|---|---|---|
| `x := f()`, когда `f` возвращает `?T` | Ошибка компиляции: у вызова должен быть блок `or` или `?` | Добавьте `or { ... }` или распространите |
| `if x`, где `x` - `?int` | Ошибка компиляции: не-bool тип | `if x != none` или проверка `if` |
| `or { none }` | Ошибка компиляции: блок должен дать `T` | `or { return none }` |
| `f()!` для функции option | Ошибка компиляции: `!` распространяет Result | `f()?` или `or` |
| `r()?` для функции result | Ошибка устаревания | `r()!` |
| Использование `x` как `int` после `if x != none` | Это всё ещё option | Держите использование внутри ветви |
| Предположение, что `match` `else` разворачивает | Он всё ещё содержит option | Используйте `or` или проверку |

## Справочник

| Форма | Значение |
|---|---|
| `?T` | `T` или `none` |
| `none` | Отсутствующее значение |
| `?int(x)` | Явное значение option |
| `x or { fallback }` | Развернуть или использовать запасное значение |
| `x or { return none }` | Развернуть или распространить |
| `x or { panic('message') }` | Развернуть или прервать |
| `x?` | Распространить `none` (вызывающий возвращает `?T`) |
| `if x := f() { } else { }` | Развернуть в ветви успеха |
| `if x != none { }` | Проверить, развёрнуто внутри ветви |
| `m[key]` | Поиск в словаре, уже option |
| `x == y`, `x == none` | Равенство option |

## Упражнения

1. Напишите `first_even(items []int) ?int`, возвращающую первое чётное число или
   `none`. Вызовите её со значением по умолчанию и с распространением `?`.
2. Дайте структуре необязательное поле. Прочитайте его через `or`, присвойте `none`, прочитайте
   снова и объясните оба вывода.
3. Вызовите функцию `?int` изнутри функции `!int`. Прочитайте ошибку, затем
   исправьте блоком `or`, возвращающим ошибку.

## Далее

[Тип Result](ch09-02-result-type.md)
