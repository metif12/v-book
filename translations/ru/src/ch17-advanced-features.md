# Глава 17: Продвинутые возможности

Большая часть V - это обычный код: значения, функции, управляющие конструкции. Эта глава
о слое над ним - о частях языка, которые работают, пока программа
ещё компилируется. Атрибуты сообщают компилятору что-то об объявлении, `$if` и `$for`
решают, что будет содержать программа, а перегрузка операторов и рефлексия времени компиляции
позволяют типу описывать себя. При хорошем использовании
они убирают дублирование и ничего не стоят во время выполнения.


## В этой главе

- [Атрибуты](ch17-01-attributes.md)
- [Условия времени компиляции](ch17-02-compile-time-conditions.md)
- [Циклы времени компиляции](ch17-03-compile-time-loops.md)

## Глубже

### `$if` в дженерик-коде

Внутри дженерик-функции параметр типа `T` известен во время компиляции, поэтому
`$if T is ...` позволяет одной функции иметь разное тело для каждого типа - без интерфейса
и без проверки типа во время выполнения:

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

### Чтение значений `-d` через `$d`

Флаг `-d` может нести значение, и `$d('name', default)` читает его во время компиляции. Тип
следует за значением по умолчанию:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` печатает `level = 3`; без флага используется значение
по умолчанию.

### Атрибуты, зависящие от сборки

`@[if condition]` компилирует объявление только когда условие истинно - так
помощник для отладки существует в debug-сборках и исчезает в release-сборках:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

`@[if]` могут нести только функции, ничего не возвращающие, потому что вызывающий
не может использовать значение, которого может не быть.

### Рефлексия времени компиляции

Каждая структура несёт метаданные, которые компилятор может прочитать: имена и типы её
полей и записанные на них атрибуты. `$for field in T.fields` обходит эти
метаданные, а `$if field.typ is ...` их сужает.

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)` - доступ к полю по имени времени компиляции. Он работает только вне
интерполяции строк - сначала присвойте его локальной переменной.

Тот же механизм один раз пишет код валидации для каждого поля:

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

Цикл исчезает во время компиляции: готовая программа содержит проверки,
развёрнутые для трёх полей, и ничего, что смотрит на метаданные во время выполнения.

Суммирующие типы открывают свои варианты так же:

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

Методы тоже можно отражать. `$method()` вызывает метод, на который сейчас
смотрит цикл:

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

### Перегрузка операторов

V намеренно консервативен в перегрузке операторов, но разрешает её для
короткого списка операторов на пользовательских типах. Оператор - это метод, имя
которого и есть оператор:

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

Определение `+` также порождает `+=`, а определение `==` и `<` порождает `!=`,
`>`, `<=` и `>=` - поэтому эти четыре нельзя написать самим:

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

Индексация перегружается через `[]`, а присваивание по индексу - через `[]=`:

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

## Частые ошибки

| Ошибка | Что происходит | Исправление |
|---|---|---|
| `@[if debug]` у функции, возвращающей значение | Ошибка компиляции: only functions that do NOT return values can have `@[if debug]` tags | Возвращайте через параметр или перенесите `$if` в тело |
| `$for x in some_array` | Тело молча не выполняется - `$for` не цикл времени выполнения | Для массивов используйте обычный `for` |
| `println('${u.$(field.name)}')` | Ошибка разбора: unexpected token `${`, expecting name | Прочитайте в локальную: `value := u.$(field.name)` |
| Определение `>` или `!=` | Ошибка компиляции: they are auto generated from `==` and `<` | Определяйте `==` и `<` |
| Вызов `@[unsafe]`-функции вне `unsafe` | Предупреждение: must be called from an `unsafe` block | Оберните вызов в `unsafe { }` |
| `$if sizeof(int) == 1` | Ошибка компиляции: cannot evaluate the condition at compile time | Используйте обычный `if` или `$compile_error` внутри поддерживаемого `$if` |

## Справочник

### Атрибуты

| Атрибут | Эффект |
|---|---|
| `@[deprecated]` | Предупреждать там, где используется объявление |
| `@[deprecated: 'reason']` | То же, с причиной в предупреждении |
| `@[inline]` / `@[noinline]` | Просить C-компилятор встроить (или не встраивать) функцию |
| `@[unsafe]` | Пометить функцию небезопасной; вызывающих предупреждают вне `unsafe` |
| `@[if flag]` | Компилировать объявление только когда истинно `flag`; функции должны ничего не возвращать |
| `@[direct_array_access]` | Доверять индексам массива программиста в функции, пропуская проверки границ |
| `@[heap]` | Всегда выделять структуру в куче (см. [Главу 18](ch18-memory-management.md)) |
| `@[packed]` | Упаковать поля структуры без выравнивания (см. [Главу 18](ch18-memory-management.md)) |

### Формы времени компиляции

| Форма | Значение |
|---|---|
| `$if cond { } $else { }` | Компилировать только подходящую ветвь |
| `$if flag ? { }` | Ветвление по `-d flag` |
| `$if cond { a } $else { b }` | То же, как выражение |
| `$for field in T.fields` | Развернуть по полям структуры |
| `$for e in T.values` | Развернуть по значениям перечисления |
| `$for v in T.variants` | Развернуть по вариантам суммирующего типа |
| `$for m in T.methods` | Развернуть по методам |
| `$for a in T.attributes` | Развернуть по атрибутам объявления |
| `$for part in 'a/b'.split('/')` | Развернуть по разбиению строки времени компиляции |
| `$d('name', default)` | Прочитать значение `-d name=value` |
| `$(field.name)` | Доступ к полю по отражённому имени |
| `$method(args)` | Вызвать метод по отражённому имени |
| `$embed_file(path)` | Встроить файл в исполняемый файл во время компиляции |
| `$compile_error('msg')` / `$compile_warn('msg')` | Остановить / предупредить компиляцию |

### Условия `$if`

| Условие | Истинно, когда |
|---|---|
| `windows`, `linux`, `macos` | Сборка под эту ОС |
| `x64` | Сборка под 64-битную цель |
| `debug` | Собрано с `-g` |
| `test` | Собрано через `v test` |
| `prealloc` | Собрано с `-prealloc` |
| `autofree` | Собрано с `-autofree` |
| `ownership` | Собрано с `-ownership` |
| `gcboehm` | Используется сборщик Boehm |
| `vgc` | Используется собственный сборщик V |
| `myflag ?` | Собрано с `-d myflag` |

### Операторы, которые можно перегрузить

| Оператор | Форма метода | Примечания |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | Составное присваивание генерируется |
| `< ==` | `fn (a T) < (b T) bool` | Порождают `> <= >=` и `!=` |
| `[]` | `fn (a T) [] (i int) E` | Чтение по индексу |
| `[]=` | `fn (mut a T) []= (i int, v E)` | Запись по индексу |

## Упражнения

1. Напишите обёртку `@[deprecated: 'use area2']` вокруг функции, вызовите её и прочитайте предупреждение.
2. Напишите `fn sum[T](values []T) T`, которая компилируется только для числовых `T`, используя `$if T is int { ... } $else $if T is f64 { ... }`.
3. Добавьте метод `validate`, использующий `$for field in Config.fields` для отвержения пустых строк, и атрибут `@[json: 'name']` на одном поле, который печатает цикл.

## Далее

[Глава 18: Управление памятью](ch18-memory-management.md)
