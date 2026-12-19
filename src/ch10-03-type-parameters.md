# Type Parameters

V has no constraint syntax: `fn sum[T: int]` is a syntax error. Instead, `T`
can do whatever the types you instantiate it with support:

- Operators: `>` works for `int`, `f64` and `string`, so `max[T]` works for
  them. A struct without `>` fails at instantiation.
- Methods: a generic function may call a method on `T` if every type it is
  called with has it:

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

- Conversions and reflection: `T(0)` converts a literal (for numeric types),
  and `T.name` is the type's name at compile time:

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

- Compile-time branches: `$if T is int` is resolved per instantiation:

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
