# Capítulo 6: Enums y Tipos Suma

Dos tipos para "uno de un conjunto fijo de cosas". Un enum es uno de un conjunto fijo de constantes con nombre - un color, un estado, una dirección. Un tipo suma es uno de un conjunto fijo de *tipos* - una forma que es o un círculo o un rectángulo, un valor que es o un int o un string. Ambos son tipos comprobados, y ambos se combinan naturalmente con `match`, la construcción de pattern matching de V.

## Enums

Un enum declara un conjunto de variantes. Cada variante tiene un valor entero, y el compilador comprueba que un valor del tipo enum sea una de ellas:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.blue
    println(c)
    println(int(c))
    match c {
        .red { println('warm') }
        .green { println('cool') }
        .blue { println('cool') }
    }
}
```
```output
blue
2
cool
```

Dentro de una rama `match`, `.red` es la forma abreviada de `Color.red`. Los enums también pueden llevar valores explícitos (`ok = 200`), usar una base entera más estrecha (`enum Code as u8`), actuar como banderas de bits con `@[flag]`, y convertir desde y hacia `int`. Todo eso está en [Enums](ch06-01-enums.md).

## Tipos suma

Un tipo suma nombra una unión de tipos existentes:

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
    println(area(Circle{radius: 5.0}))
    println(area(Rectangle{width: 10.0, height: 20.0}))
}
```
```output
78.5
200.0
```

Dentro de una rama `Circle`, el compilador sabe que `s` es un `Circle`, así que `s.radius` es legal. Ese estrechamiento es el punto: el match maneja cada variante, y cada rama ve el tipo correcto. La historia completa, incluidas las comprobaciones `is` y las conversiones `as`, está en [Tipos Suma](ch06-02-sum-types.md).

## Pattern matching

`match` compara un valor contra ramas y ejecuta la primera que encaja. También es una expresión, así que puede producir un valor:

```v
fn describe(x ?int) string {
    if v := x {
        return 'value: ${v}'
    }
    return 'no value'
}

fn main() {
    println(describe(42))
    println(describe(none))
}
```
```output
value: 42
no value
```

`if v := x` desenvuelve un opcional solo cuando tiene un valor - una de varias formas de patrón cubiertas en [Pattern Matching](ch06-03-pattern-matching.md).

## Profundizando: la exhaustividad no es uniforme

Un match sobre un tipo suma debe cubrir cada variante, o el compilador lo rechaza. Un match sobre un enum *no* se comprueba igual: omitir una variante compila, y el valor no emparejado cae en un resultado indefinido. Lista siempre cada variante del enum, o añade `else`. Esta asimetría es fácil de pasar por alto y vale la pena recordarla; se demuestra en [Pattern Matching](ch06-03-pattern-matching.md).

## En este capítulo

| Página | Qué cubre |
|---|---|
| [Enums](ch06-01-enums.md) | Variantes, valores, `from`, banderas, tipos subyacentes |
| [Tipos Suma](ch06-02-sum-types.md) | Uniones de tipos, `is`, `as`, métodos, exhaustividad |
| [Pattern Matching](ch06-03-pattern-matching.md) | Formas de `match`, rangos, opcionales, guardas vía `match true` |
| [Structs, Enums y Match](ch06-04-by-example-structs-and-enums.md) | |

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `match` sobre un enum sin `else` y omitiendo una variante | Compila; el valor no emparejado produce un resultado indefinido | Cubre cada variante o añade `else` |
| `match` sobre un tipo suma sin `else` y omitiendo una variante | `` match must be exhaustive `` | Añade la rama, o `else` |
| `s.radius` fuera de una rama `Circle` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Estrecha primero con `match` o `is` |
| `Color(2)` convertido desde un int | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | Usa `Color.from(2)` |
| `match` sobre un opcional contra un valor | `` only checks against none `` | Desenvuelve primero: `if v := x { ... }` |

## Ejercicios

1. Modela un semáforo como enum con un método `next()`, y haz match sobre él.
2. Define `type Expr = int | string` y escribe `describe(e Expr) string`.
3. Escribe un match sobre un enum que omita una variante, luego añade `else` y explica la diferencia.

## Siguiente

[Capítulo 7: Módulos y Paquetes](ch07-modules-and-packages.md)
