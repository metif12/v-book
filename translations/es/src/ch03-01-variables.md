# Variables y Mutabilidad

Una variable es un nombre para un valor. V te da un solo tipo de variable por defecto: una inmutable. Si un nombre debe apuntar a un nuevo valor más tarde, lo dices con `mut`. Esa única regla - inmutable salvo que se marque - es el hábito que pide el lenguaje, y el compilador lo impone.

## Lo básico

`:=` declara una variable y le da su primer valor. El tipo se infiere de ese valor:

```v
fn main() {
    name := 'V'
    println(name)
}
```
```output
V
```

`name` es un `string`, porque `'V'` es un literal de string.

## Inmutable por defecto

Intentar cambiarla es un error de compilación:

```v ignore
fn main() {
    name := 'V'
    name = 'Go' // error: `name` is immutable, declare it with `mut` to make it mutable
}
```

El mensaje nombra la variable y la solución. Añade `mut` y la asignación se permite:

```v
fn main() {
    mut name := 'V'
    name = 'Go'
    println(name)
}
```
```output
Go
```

`mut` no es un tipo - `name` sigue siendo un `string`. Es un permiso que se comprueba en tiempo de compilación, y no cuesta nada en tiempo de ejecución.

## Contadores y asignación compuesta

```v
fn main() {
    mut count := 0
    count = count + 1
    count++        // the same as count += 1
    count += 10
    println(count)
}
```
```output
12
```

## Declaración y asignación son distintas

`:=` declara un nombre; `=` asigna un nuevo valor a un nombre que ya existe. Declarar el mismo nombre dos veces es un error, y V tampoco deja que un bloque interno sombree un nombre externo:

```v ignore
fn main() {
    x := 1
    x := 2 // error: redefinition of `x`
}
```

```v ignore
fn main() {
    x := 1
    if x > 0 {
        x := 2 // error: redefinition of `x`
    }
}
```

Usa un nombre distinto, o asigna con `=`:

```v
fn main() {
    x := 1
    if x > 0 {
        y := 2
        println(y)
    }
    println(x)
}
```
```output
2
1
```

## Varias variables a la vez

`:=` y `=` funcionan con varios nombres, lo que hace de un intercambio una sola línea. Cada nombre que vaya a cambiar necesita su propio `mut`:

```v
fn main() {
    mut a, mut b := 1, 2
    println('${a} ${b}')
    a, b = b, a
    println('${a} ${b}')
}
```
```output
1 2
2 1
```

## Descartar un valor

`_` es el identificador en blanco: acepta un valor que no necesitas, a menudo uno de varios valores de retorno.

```v
fn min_max(a int, b int) (int, int) {
    if a < b {
        return a, b
    }
    return b, a
}

fn main() {
    _, high := min_max(3, 7)
    println(high)
}
```
```output
7
```

## Inferencia y conversión explícita

Los literales tienen un tipo por defecto: `42` es `int`, `3.14` es `f64`, `'hi'` es `string`, `true` es `bool`. V nunca convierte entre ellos implícitamente - cuando necesitas otro tipo, convierte explícitamente:

```v
fn main() {
    a := 42        // int
    b := f64(a)    // explicit conversion
    c := int(3.9)  // 3: conversion truncates
    println('${a} ${b} ${c}')
}
```
```output
42 42.0 3
```

`int` es la palabra de máquina: 8 bytes en una compilación de 64 bits, 4 en una de 32 bits. Consulta [Tipos de Datos](ch03-02-data-types.md) para todos los tipos primitivos.

## Constantes

`const` nombra un valor fijo en tiempo de compilación. Las constantes se declaran fuera de las funciones y nunca son mutables:

```v
const max_players = 8
const greeting = 'hello'

fn main() {
    println('${greeting}, up to ${max_players} players')
}
```
```output
hello, up to 8 players
```

## Profundizando: qué guarda una variable

La asignación se comporta distinto para dos grupos de tipos:

- **Tipos de valor** - `int`, `f64`, `bool`, `rune`, structs, arrays de tamaño fijo:
  `b := a` copia el valor. Cambiar `b` no puede cambiar `a`.
- **Tipos tipo referencia** - `string`, arrays, maps, canales: la variable es
  una pequeña cabecera que apunta a datos compartidos. `b := a` copia la cabecera, no
  los datos, así que ambos nombres ven el mismo buffer. Usa `.clone()` para una copia
  independiente.

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a          // the same buffer
    b[0] = 99
    println(a)          // [99, 2, 3]
    mut c := a.clone()  // an independent copy
    c[1] = 7
    println(a)          // [99, 2, 3]
    println(c)          // [99, 7, 3]
}
```
```output
[99, 2, 3]
[99, 2, 3]
[99, 7, 3]
```

Esto importa cuando un array se pasa a una función o se guarda en un struct. El panorama completo, incluyendo cuándo copia V y cuándo comparte, está en [Capítulo 4: Propiedad y Memoria](ch04-ownership-and-memory.md).

Una variable sin usar solo es una advertencia, pero vale la pena corregirla - normalmente significa un error de tipeo:

```v
fn main() {
    unused := 1
}
```

Una cosa más que sorprende a quienes vienen de otros lenguajes: el desbordamiento de enteros se envuelve en silencio en lugar de entrar en pánico. El máximo de `i64` más uno es el mínimo de `i64`.

## Errores comunes

| Error | Qué dice el compilador | Solución |
|---|---|---|
| Asignar a una variable sin `mut` | `` `x` is immutable, declare it with `mut` to make it mutable `` | Escribe `mut x := ...` |
| Declarar un nombre dos veces | `` redefinition of `x` `` | Asigna con `=`, o elige un nombre nuevo |
| Mezclar `int` y `f64` | Un error de tipos incompatibles | Convierte explícitamente: `f64(n)` |
| Esperar que `:=` reasigne | `` redefinition of `x` `` | Usa `=` |

## Ejercicios

1. Declara `mut score := 10`, súmale 5, duplícalo, luego imprímelo.
2. Intercambia dos números en una sola sentencia sin una tercera variable.
3. Predice qué imprime `println(int(2.9))`, luego compruébalo.

## Siguiente

[Tipos de Datos](ch03-02-data-types.md)
