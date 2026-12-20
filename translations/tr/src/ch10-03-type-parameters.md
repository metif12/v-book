# Tip parametreleri

V'de kısıt sözdizimi yoktur: `fn sum[T: int]` bir sözdizimi hatasıdır. Bunun yerine `T`, onu örneklediğiniz tiplerin desteklediği her şeyi yapabilir:

- Operatörler: `>` `int`, `f64` ve `string` için çalışır, yani `max[T]` onlar için çalışır. `>` olmayan bir struct örneklemede başarısız olur.
- Metotlar: generic bir fonksiyon, çağrıldığı her tip onda varsa `T` üzerinde bir metot çağırabilir:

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

- Dönüşümler ve reflection: `T(0)` bir sabiti dönüştürür (sayısal tipler için) ve `T.name` derleme zamanında tipin adıdır:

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

- Derleme zamanı dalları: `$if T is int` her örnekleme için çözümlenir:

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
