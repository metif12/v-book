# Capítulo 10: Genéricos

Los genéricos te permiten escribir código que funciona con cualquier tipo. Un parámetro de tipo - la `T` en `[T]` - representa un tipo concreto elegido por el llamador, así que una definición de `Stack` sirve para `Stack[int]`, `Stack[string]` y cualquier otro tipo de elemento sin renunciar al tipado estático.

V resuelve los genéricos en tiempo de compilación. Para cada tipo que usas, el compilador produce una versión concreta del código - la salida en C de un programa que llama `max[int]` y `max[f64]` contiene dos funciones separadas, una por tipo.

## Lo básico

Una función genérica declara sus parámetros de tipo entre corchetes:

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

`T` se infiere de los argumentos, así que `max(3, 7)` es `max[int]`. También puedes nombrar el tipo explícitamente: `max[int](3, 7)`.

## Structs genéricos

Un struct también puede llevar parámetros de tipo, y los métodos los repiten:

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

El tipo de elemento debe escribirse en el lugar de construcción: `Stack{}` no puede inferir `T` de la nada.

Un struct puede tener varios parámetros, y un método los ve todos:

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

## Qué puede hacer un parámetro de tipo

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

## Profundizando

**La inferencia funciona desde los argumentos, no desde el lado izquierdo.** `Stack{}` falla con "could not infer generic type `T` in generic struct `Stack[T]`"; escribe `Stack[int]{}`.

**Las funciones genéricas se componen.** Una función puede recibir otra función, y los parámetros de tipo fluyen a través:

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

**Los helpers genéricos para maps necesitan dos parámetros.** El tipo de clave y el de valor son independientes:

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

**Los métodos pueden añadir su propio parámetro.** La `T` del receptor y la `U` del método son separadas:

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

**Los structs genéricos pueden guardar opcionales**, que es como un contenedor expresa una ranura vacía:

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

**Existen otras formas genéricas**: interfaces (`interface Speaker[T]`), alias de tipos suma (`type Value[T] = Foo | Bar`), y alias simples (`type List[T] = []T`):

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

**La reflexión sobre un struct genérico** está disponible en tiempo de compilación:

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

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `Stack{}` | Error de compilación: could not infer generic type `T` | `Stack[int]{}` |
| `fn f[T: int]` | Error de sintaxis: unexpected token `:` | V no tiene restricciones; usa las operaciones que necesitas |
| `a > b` sobre un struct `T` | Error de compilación al instanciar | Dale el operador al tipo, o usa otro tipo |
| Llamar `x.hello()` sobre un `T` sin `hello()` | Error de compilación al instanciar | Pasa solo tipos que lo implementen |
| Olvidar el tipo en un literal de struct | Error de inferencia | Escribe `Stack[int]{}` |

## Referencia

| Forma | Significado |
|---|---|
| `fn f[T](x T) T` | Una función genérica |
| `f[int](x)` | Instanciación explícita |
| `struct S[T] { }` | Un struct genérico |
| `S[int]{}` | Instanciarlo |
| `fn (s S[T]) m() T` | Un método sobre un struct genérico |
| `fn (s S[T]) m[U](...)` | Un método con su propio parámetro |
| `interface I[T] { }` | Una interfaz genérica |
| `type L[T] = []T` | Un alias genérico |
| `T(0)`, `sizeof(T)`, `T.name` | Operaciones dentro de código genérico |
| `$if T is int { }` | Rama de tipo en tiempo de compilación |
| `$for field in T.fields { }` | Reflexión de campos en tiempo de compilación |

## Ejercicios

1. Escribe `min[T]` y llámalo con valores `int`, `f64` y `string`.
2. Escribe una `Queue[T]` genérica con `push` y `pop() ?T`, y vacíala hasta que devuelva `none`.
3. Escribe `contains[T](items []T, x T) bool` usando `==`. ¿Con qué tipos se puede llamar, y por qué?
