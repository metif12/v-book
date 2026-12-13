# Tipo Option

Un option es un valor que puede estar ausente: `?T` es o un `T` o `none`. V no tiene `null`, así que "aquí no hay nada" es un tipo que el compilador te obliga a manejar. Una búsqueda en map que no encuentra o una búsqueda que no halla nada devuelven un option.

## Lo básico

Una función que devuelve `?T` o devuelve un valor o `none`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { -1 })
    println(half(7) or { -1 })
    println(half(10))
}
```
```output
5
-1
Option(5)
```

El bloque `or` se ejecuta solo cuando el resultado es `none`, y su última expresión es el valor de reserva. Imprimir un option directamente muestra su envoltorio: `Option(5)`.

## Crear un option

Cualquier expresión se puede convertir en option con un cast, y varias operaciones estándar ya devuelven uno - una búsqueda en map, por ejemplo:

```v
fn main() {
    a := ?int(42)
    b := ?int(none)
    println(a or { 0 })
    println(b or { 8080 })
    m := {
        'v': 1
    }
    println(m['v'] or { 0 })
    println(m['missing'] or { 0 })
}
```
```output
42
8080
1
0
```

Un campo de struct también puede ser opcional, que es como una configuración expresa "no asignado":

```v
struct Config {
mut:
    port ?int
}

fn main() {
    mut c := Config{}
    println(c.port or { 80 })
    c.port = 8080
    println(c.port or { 80 })
    c.port = none
    println(c.port or { 80 })
}
```
```output
80
8080
80
```

## Desenvolver

Cuatro formas cubren la mayor parte del código. La primera es un valor por defecto:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { 0 })
    println(half(8) or { panic('no half') })
}
```
```output
5
4
```

La segunda sale de la función - `or { return }` en `main`, `or { return none }` en otra función option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn quarter(n int) ?int {
    h := half(n) or { return none }
    return h / 2
}

fn main() {
    println(quarter(8) or { -1 })
    println(quarter(7) or { -1 })
}
```
```output
2
-1
```

La tercera es la guarda `if`, que desenvuelve solo en su rama de éxito:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    if x := half(10) {
        println('half is ${x}')
    } else {
        println('no half')
    }
    if x := half(7) {
        println('half is ${x}')
    } else {
        println('no half')
    }
}
```
```output
half is 5
no half
```

La cuarta propaga `none` al llamador con `?`:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

`?` solo se permite en una función que a su vez devuelve un option.

## Profundizando

**`or` debe producir el tipo del valor, o salir.** `x or { none }` es un error de compilación: el bloque debe aportar un `int`, no `none`. Escribe `or { return none }` cuando quieras propagar.

**Un option no es un booleano.** `if x` donde `x` es `?int` falla con "non-bool type `?int` used as if condition". Usa `if x != none`, una guarda `if`, u `or`.

**`if x != none` desenvuelve solo dentro de la rama.** Fuera, `x` vuelve a ser un option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    if x != none {
        println(x + 1)
    }
    println(x)
}
```
```output
6
Option(5)
```

La primera línea imprime `6`; la segunda imprime `Option(5)`, porque la comprobación no cambió la variable.

**`match` tampoco desenvuelve.** Una rama `none` funciona, pero la rama `else` sigue recibiendo el option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    match x {
        none { println('none') }
        else { println('some ${x}') }
    }
}
```
```output
some Option(5)
```

Imprime `some Option(5)`. Prefiere `or` o la guarda `if` cuando quieras el valor desenvuelto.

**Los options se comparan por valor.** `==` y `!=` funcionan entre dos options del mismo tipo, y contra `none`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    a := half(10)
    b := half(10)
    c := half(8)
    println(a == b)
    println(a == c)
    println(a == none)
}
```
```output
true
false
false
```

**`?` y `!` no son intercambiables.** `?` propaga solo un option; sobre una llamada result está deprecado ("propagating a Result like an Option is deprecated, use `r(n)!`"). `!` sobre una llamada option es un error de compilación.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `x := f()` cuando `f` devuelve `?T` | Error de compilación: la llamada debe tener un bloque `or` o `?` | Añade `or { ... }` o propaga |
| `if x` donde `x` es `?int` | Error de compilación: tipo no bool | `if x != none` o una guarda `if` |
| `or { none }` | Error de compilación: el bloque debe aportar un `T` | `or { return none }` |
| `f()!` sobre una función option | Error de compilación: `!` propaga Results | `f()?` u `or` |
| `r()?` sobre una función result | Error de deprecación | `r()!` |
| Usar `x` como `int` después de `if x != none` | Sigue siendo un option | Mantén el uso dentro de la rama |
| Asumir que el `else` de `match` desenvuelve | Sigue conteniendo el option | Usa `or` o una guarda |

## Referencia

| Forma | Significado |
|---|---|
| `?T` | Un `T` o `none` |
| `none` | El valor ausente |
| `?int(x)` | Un valor option explícito |
| `x or { fallback }` | Desenvuelve, o usa el valor de reserva |
| `x or { return none }` | Desenvuelve, o propaga |
| `x or { panic('message') }` | Desenvuelve, o aborta |
| `x?` | Propaga `none` (el llamador devuelve `?T`) |
| `if x := f() { } else { }` | Desenvuelve en la rama de éxito |
| `if x != none { }` | Comprueba, desenvuelto dentro de la rama |
| `m[key]` | Una búsqueda en map, ya un option |
| `x == y`, `x == none` | Igualdad de options |

## Ejercicios

1. Escribe `first_even(items []int) ?int` que devuelva el primer número par, o `none`. Llámalo con un valor por defecto y con propagación `?`.
2. Dale a un struct un campo opcional. Léelo con `or`, asigna `none`, léelo otra vez, y explica las dos salidas.
3. Llama una función `?int` desde dentro de una función `!int`. Lee el error, luego arréglalo con un bloque `or` que devuelva un error.

## Siguiente

[Tipo Result](ch09-02-result-type.md)
