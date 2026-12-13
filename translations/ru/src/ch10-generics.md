# Глава 10: Дженерики

Дженерики позволяют писать код, который работает с любым типом. Параметр типа -
`T` в `[T]` - обозначает конкретный тип, выбранный вызывающим, поэтому одно определение
`Stack` обслуживает `Stack[int]`, `Stack[string]` и любой другой тип элементов,
не отказываясь от статической типизации.

V разрешает дженерики во время компиляции. Для каждого используемого типа компилятор
производит конкретную версию кода - C-вывод программы, вызывающей
`max[int]` и `max[f64]`, содержит две отдельные функции, по одной на тип.

## Основы

Дженерик-функция объявляет свои параметры типа в квадратных скобках:

```v
fn max[T](a T, b T) T {
    return if a > b { a } else { b }
}

fn main() {
    println(max(3, 7))
    println(max(3.14, 2.71))
    println(max('apple', 'pear'))
    println(max[int](3, 7))
}
```
```output
7
3.14
pear
7
```

`T` выводится из аргументов, поэтому `max(3, 7)` - это `max[int]`. Можно также
назвать тип явно: `max[int](3, 7)`.

## Дженерик-структуры

Структура тоже может нести параметры типа, и методы повторяют их:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) pop() ?T {
    if s.items.len == 0 {
        return none
    }
    return s.items.pop()
}

fn main() {
    mut s := Stack[int]{}
    s.push(1)
    s.push(2)
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
}
```
```output
2
1
-1
```

Тип элемента нужно указать в месте создания: `Stack{}` не может
вывести `T` из ничего.

У структуры может быть несколько параметров, и метод видит их все:

```v
struct Pair[A, B] {
    first  A
    second B
}

fn (p Pair[A, B]) describe() string {
    return '${p.first} and ${p.second}'
}

fn main() {
    p := Pair[int, string]{first: 1, second: 'one'}
    println(p.describe())
}
```
```output
1 and one
```

## Что может параметр типа

В V нет синтаксиса ограничений: `fn sum[T: int]` - синтаксическая ошибка. Вместо этого `T`
может делать всё, что поддерживают типы, которыми вы его инстанцируете:

- Операторы: `>` работает для `int`, `f64` и `string`, поэтому `max[T]` работает для
  них. Структура без `>` падает при инстанцировании.
- Методы: дженерик-функция может вызывать метод у `T`, если у каждого типа, с
  которым её вызывают, он есть:

```v
struct User {
    name string
}

fn (u User) hello() string {
    return 'hi ${u.name}'
}

fn greet[T](x T) string {
    return x.hello()
}

fn main() {
    println(greet(User{name: 'V'}))
}
```
```output
hi V
```

- Преобразования и рефлексия: `T(0)` преобразует литерал (для числовых типов),
  а `T.name` - имя типа во время компиляции:

```v
fn sum[T](items []T) T {
    mut total := T(0)
    for item in items {
        total += item
    }
    return total
}

fn describe[T](x T) string {
    return '${T.name}: ${x}'
}

fn main() {
    println(sum([1, 2, 3]))
    println(sum([1.0, 2.0, 3.0]))
    println(describe(1))
    println(describe('hi'))
}
```
```output
6
6.0
int: 1
string: hi
```

- Ветвления времени компиляции: `$if T is int` разрешается для каждого инстанцирования:

```v
fn kind[T](x T) string {
    $if T is int {
        return 'int ${x}'
    } $else $if T is string {
        return 'string ${x}'
    } $else {
        return 'other'
    }
}

fn main() {
    println(kind(1))
    println(kind('hi'))
    println(kind(1.5))
}
```
```output
int 1
string hi
other
```

## Глубже

**Вывод работает из аргументов, а не из левой стороны.** `Stack{}` падает
с «could not infer generic type `T` in generic struct `Stack[T]`»; напишите
`Stack[int]{}`.

**Дженерик-функции компонуются.** Функция может принимать другую функцию, и
параметры типа протекают через неё:

```v
fn map_items[T, U](items []T, f fn (T) U) []U {
    mut out := []U{cap: items.len}
    for item in items {
        out << f(item)
    }
    return out
}

fn main() {
    println(map_items([1, 2, 3], fn (x int) string { return 'n${x}' }))
}
```
```output
['n1', 'n2', 'n3']
```

**Дженерик-помощникам для словарей нужны два параметра.** Типы ключа и значения
независимы:

```v
fn get_or[K, V](m map[K]V, key K, fallback V) V {
    return m[key] or { fallback }
}

fn main() {
    m := {
        'a': 1
        'b': 2
    }
    println(get_or(m, 'a', 0))
    println(get_or(m, 'z', 0))
}
```
```output
1
0
```

**Метод может добавить собственный параметр.** `T` приёмника и
`U` метода раздельны:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) map[U](f fn (T) U) []U {
    mut out := []U{}
    for item in s.items {
        out << f(item)
    }
    return out
}

fn main() {
    mut s := Stack[int]{}
    s.push(2)
    s.push(3)
    println(s.map(fn (x int) string { return x.str() }))
}
```
```output
['2', '3']
```

**Дженерик-структуры могут хранить option** - так контейнер выражает
пустой слот:

```v
struct Box[T] {
    value ?T
}

fn main() {
    b := Box[int]{}
    println(b.value or { -1 })
    c := Box[int]{value: 5}
    println(c.value or { -1 })
}
```
```output
-1
5
```

**Существуют и другие дженерик-формы**: интерфейсы (`interface Speaker[T]`), псевдонимы
суммирующих типов (`type Value[T] = Foo | Bar`) и обычные псевдонимы (`type List[T] = []T`):

```v
type List[T] = []T

fn main() {
    x := List[int]([7, 8])
    println(x[0])
}
```
```output
7
```

**Рефлексия по дженерик-структуре** доступна во время компиляции:

```v
struct User {
    name string
    age  int
}

fn fields[T](x T) {
    $for field in T.fields {
        println(field.name)
    }
}

fn main() {
    fields(User{name: 'V', age: 3})
}
```
```output
name
age
```

## Частые ошибки

| Ошибка | Что происходит | Исправление |
|---|---|---|
| `Stack{}` | Ошибка компиляции: could not infer generic type `T` | `Stack[int]{}` |
| `fn f[T: int]` | Синтаксическая ошибка: unexpected token `:` | В V нет ограничений; используйте нужные операции |
| `a > b` для структуры `T` | Ошибка компиляции при инстанцировании | Дайте типу эту операцию или используйте другой тип |
| Вызов `x.hello()` у `T` без `hello()` | Ошибка компиляции при инстанцировании | Передавайте только типы, которые его реализуют |
| Забыт тип в литерале структуры | Ошибка вывода | Напишите `Stack[int]{}` |

## Справочник

| Форма | Значение |
|---|---|
| `fn f[T](x T) T` | Дженерик-функция |
| `f[int](x)` | Явное инстанцирование |
| `struct S[T] { }` | Дженерик-структура |
| `S[int]{}` | Её инстанцирование |
| `fn (s S[T]) m() T` | Метод дженерик-структуры |
| `fn (s S[T]) m[U](...)` | Метод со своим параметром |
| `interface I[T] { }` | Дженерик-интерфейс |
| `type L[T] = []T` | Дженерик-псевдоним |
| `T(0)`, `sizeof(T)`, `T.name` | Операции внутри дженерик-кода |
| `$if T is int { }` | Ветвление по типу времени компиляции |
| `$for field in T.fields { }` | Рефлексия по полям времени компиляции |

## Упражнения

1. Напишите `min[T]` и вызовите её со значениями `int`, `f64` и `string`.
2. Напишите дженерик `Queue[T]` с `push` и `pop() ?T` и опустошите её, пока она
   не вернёт `none`.
3. Напишите `contains[T](items []T, x T) bool`, используя `==`. С какими типами её можно
   вызывать и почему?
