# Tipos Suma

Un tipo suma es un tipo que guarda exactamente uno de un conjunto fijo de otros tipos. Es la respuesta de V a "este valor es o un círculo o un rectángulo" sin recurrir a una interfaz o a un blob sin tipo: el compilador conoce cada variante posible, y un `match` puede manejar cada una con los campos correctos.

## Lo básico

Declara un tipo suma con `type Name = A | B | C`:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    c := Circle{radius: 5.0}
    r := Rectangle{width: 10.0, height: 20.0}
    println(area(c))
    println(area(r))
}
```
```output
78.5
200.0
```

Pasar un `Circle` donde se espera un `Shape` convierte implícitamente. Dentro de la rama `Circle` el compilador estrecha `s` a `Circle`, así que `s.radius` es legal. La conversión también puede ser explícita: `Shape(c)`.

## `is` y `as`

`is` prueba la variante, y dentro de un `if` estrecha el tipo:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn describe(s Shape) string {
    if s is Circle {
        return 'circle with radius ${s.radius}'
    }
    return 'rectangle'
}

fn main() {
    println(describe(Circle{radius: 2.0}))
    println(describe(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
circle with radius 2.0
rectangle
```

`as` convierte un valor suma a una variante cuando ya sabes cuál es:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    s := Shape(Circle{radius: 2.0})
    if s is Circle {
        c := s as Circle
        println(c.radius)
    }
}
```
```output
2.0
```

Una conversión `as` sobre la variante equivocada es un pánico en tiempo de ejecución, no un error de compilación. El pánico dice `as cast: cannot cast main.Rectangle to main.Circle`. Prefiere `match` o una comprobación `is`.

## Varias variantes en una rama

Una rama puede listar más de un tipo cuando se manejan igual:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn kind(s Shape) string {
    return match s {
        Circle, Rectangle { 'shape' }
    }
}

fn main() {
    println(kind(Circle{radius: 1.0}))
    println(kind(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
shape
shape
```

La rama no se estrecha a una sola variante, así que no puedes leer campos específicos de variante dentro de ella.

## Métodos en un tipo suma

Los métodos se asocian al tipo suma como a cualquier otro tipo, y cada uno hace match sobre `self`:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn (s Shape) area() f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn (s Shape) str() string {
    return match s {
        Circle { 'circle(${s.radius})' }
        Rectangle { 'rect(${s.width}x${s.height})' }
    }
}

fn main() {
    shapes := [Shape(Circle{radius: 1.0}), Shape(Rectangle{width: 2.0, height: 3.0})]
    for s in shapes {
        println('${s} area=${s.area()}')
    }
}
```
```output
circle(1.0) area=3.14
rect(2.0x3.0) area=6.0
```

## Primitivos y arrays como variantes

Las variantes no tienen que ser structs - cualquier tipo sirve, incluidos primitivos, arrays y referencias:

```v
type Value = int | string | []int

fn show(v Value) string {
    return match v {
        int { 'int ${v}' }
        string { 'string ${v}' }
        []int { 'ints ${v}' }
    }
}

fn main() {
    println(show(1))
    println(show('hi'))
    println(show([1, 2]))
}
```
```output
int 1
string hi
ints [1, 2]
```

## Profundizando

### Los matches deben ser exhaustivos

Cada variante del tipo suma debe aparecer en un `match`, o el compilador lo rechaza:

```v ignore
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { s.radius } // error: match must be exhaustive (add `Rectangle` or `else`)
    }
}
```

Una vez cubiertas todas las variantes, añadir `else` es en sí un error: el compilador dice que el match es exhaustivo y que `else` es innecesario. Usa `else` solo mientras alguna variante esté genuinamente sin manejar.

### Igualdad e impresión

Los valores suma se comparan con `==` y `!=` cuando sus cargas útiles lo hacen, y se imprimen como el tipo suma envolviendo la variante:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    a := Shape(Circle{radius: 1.0})
    b := Shape(Circle{radius: 1.0})
    c := Shape(Rectangle{width: 1.0, height: 2.0})
    println(a == b)
    println(a == c)
    println(a)
}
```
```output
true
false
Shape(Circle{
    radius: 1.0
})
```

### Una declaración `type` de un solo tipo es un tipo distinto

`type One = Circle` no es un alias: es un tipo nuevo con nombre cuya única variante es `Circle`, y se imprime como `One(Circle{...})`.

### Los tipos suma pueden guardar referencias

Una variante puede ser una referencia, lo que evita que una estructura recursiva copie sus hijos:

```v
type Node = &Leaf | &Branch

struct Leaf {
    value int
}

struct Branch {
    left  int
    right int
}

fn main() {
    l := &Leaf{value: 1}
    n := Node(l)
    println(n is &Leaf)
    println(match n {
        &Leaf { n.value }
        &Branch { n.left + n.right }
    })
}
```
```output
true
1
```

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Omitir una variante en `match` | `` match must be exhaustive `` | Añade la rama o `else` |
| `else` cuando todas las variantes están cubiertas | `` match expression is exhaustive, `else` is unnecessary `` | Quita el `else` |
| `s.radius` sin estrechar | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Usa una rama `Circle` o `if s is Circle` |
| `s as Circle` sobre un `Rectangle` | Pánico en tiempo de ejecución: `as cast: cannot cast ...` | Comprueba con `is` primero, o usa `match` |
| Añadir `none` como variante | `` named sum type cannot have none as its variant `` | Usa `?Shape` para un tipo suma opcional |
| Esperar el despacho dinámico de una interfaz | Un tipo suma es un conjunto cerrado de tipos concretos | Usa una interfaz para polimorfismo abierto |

## Referencia

| Forma | Significado |
|---|---|
| `type S = A ...` | Declara un tipo suma; las variantes se separan con `|` |
| `S(a)` | Convierte una variante al tipo suma |
| `match s { A { ... } B { ... } }` | Maneja cada variante, estrechada |
| `s is A` | Prueba la variante; estrecha dentro de `if` |
| `s as A` | Convierte a una variante; entra en pánico si es errónea |

## Ejercicios

1. Define `type Expr = int | string`, luego escribe `describe(e Expr) string` con un `match`.
2. Añade una variante `Square` a `Shape` y un método `perimeter()` que maneje cada variante.
3. Llama `as` sobre la variante equivocada una vez, lee el pánico, luego reescríbelo con `is`.

## Siguiente

[Pattern Matching](ch06-03-pattern-matching.md)
