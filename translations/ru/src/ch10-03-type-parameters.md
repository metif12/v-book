# Type Parameters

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
