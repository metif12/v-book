# Métodos

Un método es una función con un receptor: el valor sobre el que se llama. El receptor se escribe entre paréntesis antes del nombre:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.str())
    println(p)
    println('p = ${p}')
}
```
```output
(10, 20)
(10, 20)
p = (10, 20)
```

`str()` es especial: `println` y la interpolación de strings lo llaman cuando un tipo lo define, por eso el struct se imprime como `(10, 20)` en lugar de sus campos crudos.

## Los receptores por valor trabajan sobre una copia

Un receptor sin `mut` es una copia del valor. El método puede leerla, y cambiarla solo cambiaría la copia:

```v
struct Counter {
mut:
    n int
}

fn (c Counter) peek() int {
    return c.n
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{n: 1}
    c.inc()
    println(c.peek())
    println(c.n)
}
```
```output
2
2
```

`inc` tiene un receptor `mut`: cambia el original, y la variable debe declararse `mut` en el lugar de la llamada. `peek` no puede cambiar nada.

## Receptores puntero

`&T` como receptor pasa la dirección en lugar del valor - útil para structs grandes que solo quieres leer:

```v
struct Point {
    x int
    y int
}

fn (p &Point) shifted(dx int) Point {
    return Point{x: p.x + dx, y: p.y}
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.shifted(5))
}
```
```output
Point{
    x: 15
    y: 20
}
```

## Métodos en alias

Un alias de tipo también puede tener métodos, que es como añades comportamiento a un primitivo:

```v
type Celsius = f64

fn (c Celsius) fahrenheit() f64 {
    return f64(c) * 9.0 / 5.0 + 32.0
}

fn main() {
    println(Celsius(100).fahrenheit())
}
```
```output
212.0
```

La conversión `f64(c)` es necesaria: un alias es un tipo distinto, y V convierte explícitamente.

## Encadenamiento

Un método que devuelve un valor se puede encadenar:

```v
struct Vec {
    x int
    y int
}

fn (v Vec) add(o Vec) Vec {
    return Vec{x: v.x + o.x, y: v.y + o.y}
}

fn main() {
    a := Vec{x: 1, y: 2}
    b := Vec{x: 3, y: 4}
    println(a.add(b).add(a))
}
```
```output
Vec{
    x: 5
    y: 8
}
```

## Profundizando

- Los métodos viven en el espacio de nombres del tipo: `Point.str` y `Vec.str` no chocan, pero no puedes sobrecargar un nombre en el mismo tipo con distintos tipos de parámetro.
- Un receptor `mut` se pasa por referencia - la misma regla que los argumentos de función `mut` ([Funciones](ch03-03-functions.md)).
- Los conjuntos de métodos de una interfaz están hechos de métodos, así que un tipo "implementa" una interfaz teniendo los métodos correctos (consulta [Características Avanzadas](ch12-advanced-features.md)).

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Llamar un método `mut` sobre un valor no `mut` | Error de compilación | Declara la variable `mut` |
| Esperar que un receptor por valor mute | Cambia una copia | Usa un receptor `mut` |
| `fn str() string` sin receptor | Es una función simple, no un método | Añade `(p Point)` |
| Olvidar el tipo del receptor | Error de compilación | Escribe el receptor explícitamente |

## Ejercicios

1. Dale a un struct `Rectangle` los métodos `area()` y `scale(factor int)`.
2. Define `str()` en un struct `Money` para que se imprima como `12.50 USD`.
3. Añade un alias `Celsius` y los métodos `fahrenheit()` y `kelvin()`.

## Siguiente

[Structs Incrustados](ch05-03-embedded-structs.md)
