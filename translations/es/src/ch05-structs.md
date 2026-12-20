# Capítulo 5: Structs

Un struct es un grupo con nombre de campos: un tipo nuevo construido a partir de otros existentes. Es como V modela un punto, un usuario, una configuración o un nodo de árbol, y es la forma que toma la mayor parte de los datos de un programa. V no tiene clases - los structs guardan los datos, y los métodos son funciones asociadas a un tipo - así que este capítulo cubre toda la historia de objetos: definir structs, darles métodos, componerlos incrustándolos, y controlar qué pueden ver otros módulos.

## Lo básico

Una declaración de struct lista los campos como `name type`, y un literal de struct los rellena por nombre:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 10, y: 20}
    println('(${p.x}, ${p.y})')
    println(p)
}
```
```output
(10, 20)
Point{
    x: 10
    y: 20
}
```

Los campos se leen con un punto. También hay una forma posicional, `Point{10, 20}`, que sigue el orden de la declaración - útil para tipos cortos, arriesgada cuando el orden cambia.

Los campos de un struct son inmutables por defecto, y la variable que contiene el struct también. Cambiar un campo requiere `mut` en ambos lugares:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

`mut:` es una cabecera de sección: cada campo debajo es mutable en una instancia `mut`. `pub:`, `pub mut:` y formas en línea como `pub mut d int` controlan la visibilidad y se cubren en [Modificadores de Acceso](ch05-04-access-modifiers.md).

## Métodos

Un método es una función cuyo primer parámetro es su receptor:

```v
struct Point {
    x int
    y int
}

fn (p Point) distance_sq() int {
    return p.x * p.x + p.y * p.y
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 3, y: 4}
    println(p.distance_sq())
    println(p)
}
```
```output
25
(3, 4)
```

Un receptor por valor trabaja sobre una copia; un receptor `mut` puede cambiar el original. `str()` es especial: `println` y la interpolación de strings lo llaman, por eso `p` se imprime como `(3, 4)` en lugar del volcado de campos por defecto. Los detalles, incluidos los receptores puntero, están en [Métodos](ch05-02-methods.md).

## Structs incrustados

Incrustar pone un struct dentro de otro sin un nombre de campo. Los campos y métodos del tipo interno se promueven al externo:

```v
struct Point {
    x int
    y int
}

struct Circle {
    Point
    radius f64
}

fn main() {
    c := Circle{
        Point: Point{x: 0, y: 0}
        radius: 5.0
    }
    println('(${c.x}, ${c.y}) r=${c.radius}')
}
```
```output
(0, 0) r=5.0
```

Esto es composición, no herencia: no hay despacho virtual, y un `Circle` no es un `Point`. Consulta [Structs Incrustados](ch05-03-embedded-structs.md).

## Modificadores de acceso

Los campos son privados a su módulo por defecto. `pub` hace que un campo sea legible desde otros módulos, y `pub mut` lo hace legible pero aún escribible solo dentro del módulo padre:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com'
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

La matriz completa, más la visibilidad de métodos y declaraciones, está en [Modificadores de Acceso](ch05-04-access-modifiers.md).

## Profundizando: una copia de struct es superficial

Asignar un struct copia sus campos. Los campos escalares se copian por completo, pero los campos de array, map y string son cabeceras que apuntan a datos compartidos, así que la copia comparte esos datos:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
}
```
```output
1
[99, 2]
```

`h.inner.n` se queda en `1` (el struct interno se copió), mientras que `h.items` cambia (el buffer del array es compartido). Es la misma división valor-versus-referencia que las variables simples, descrita en [Variables y Mutabilidad](ch03-01-variables.md).

Las declaraciones de struct también aceptan atributos que cambian cómo se construyen los literales o cómo se dispone el tipo. Los más comunes son `@[required]` (un campo debe asignarse en cada literal), `@[params]` (un argumento struct final se puede omitir), `@[noinit]` (el tipo no se puede construir fuera de su módulo) y `@[packed]` (sin relleno entre campos, para interoperabilidad con C). Cada uno se demuestra en [Definiendo Structs](ch05-01-defining-structs.md).

## En este capítulo

| Página | Qué cubre |
|---|---|
| [Definiendo Structs](ch05-01-defining-structs.md) | Declaraciones, literales, valores por defecto, sintaxis de actualización, atributos |
| [Métodos](ch05-02-methods.md) | Receptores, `str()`, receptores puntero, encadenamiento |
| [Structs Incrustados](ch05-03-embedded-structs.md) | Promoción de campos y métodos, choques de nombres |
| [Modificadores de Acceso](ch05-04-access-modifiers.md) | `pub`, `mut`, `pub mut`, fronteras de módulos |
| [Struct Internals](ch05-06-struct-internals.md) | |

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `p.x = 5` en un campo declarado `x int` | `` field `x` of struct `Point` is immutable `` | Declara el campo bajo `mut:` y la variable `mut` |
| Cambiar un campo a través de una variable no `mut` | La variable es inmutable | Escribe `mut p := ...` |
| Asumir que una copia de struct copia arrays en profundidad | Ambas copias comparten el buffer del array | Clona el campo: `h2.items = h.items.clone()` |
| Tratar la incrustación como herencia | Un `Circle` no se acepta donde se espera un `Point` | Pasa `c.Point`, o usa una interfaz |
| Literal posicional tras reordenar campos | Los valores caen en campos equivocados, o error de tipo | Usa campos con nombre: `Point{x: 1, y: 2}` |

## Ejercicios

1. Modela un `Book` con `title`, `author` y un campo `tags []string`, luego imprímelo con un método `str()`.
2. Dale a un struct `Counter` un método `increment()` con receptor `mut` y llámalo tres veces.
3. Incrusta un struct `Timestamp` en un `Note`, luego llama el método promovido a través del `Note`.

## Siguiente

[Capítulo 6: Enums y Tipos Suma](ch06-enums-and-sum-types.md)
