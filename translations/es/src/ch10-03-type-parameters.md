# Parámetros de tipo

V no tiene sintaxis de restricciones: `fn sum[T: int]` es un error de sintaxis. En su lugar, `T` puede hacer lo que soporten los tipos con los que lo instancias:

- Operadores: `>` funciona para `int`, `f64` y `string`, así que `max[T]` funciona para ellos. Un struct sin `>` falla al instanciarse.
- Métodos: una función genérica puede llamar un método sobre `T` si todo tipo con el que se llama lo tiene:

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

- Conversiones y reflexión: `T(0)` convierte un literal (para tipos numéricos), y `T.name` es el nombre del tipo en tiempo de compilación:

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

- Ramas de tiempo de compilación: `$if T is int` se resuelve por instanciación:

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
