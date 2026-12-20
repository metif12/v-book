# Pattern Matching

`match` es la bifurcación múltiple de V. Compara un valor contra una lista de patrones, ejecuta la primera rama que encaja, y - a diferencia de un `switch` en muchos lenguajes - es una expresión, así que toda la construcción puede producir un valor. Funciona con números, strings, runes, enums, opcionales y tipos suma, lo que lo hace el compañero natural del [Capítulo 6](ch06-enums-and-sum-types.md).

## Lo básico

Cada rama es un patrón seguido de un bloque. `else` atrapa lo que ningún patrón emparejó:

```v
fn grade(n int) string {
    return match n {
        0, 1, 2 { 'low' }
        3...5 { 'mid' }
        6...100 { 'high' }
        else { 'other' }
    }
}

fn main() {
    for n in [0, 4, 6, 101] {
        println('${n}: ${grade(n)}')
    }
}
```
```output
0: low
4: mid
6: high
101: other
```

Las comas listan varios valores para una rama, y `a...b` es un rango inclusivo: `3...5` empareja `3`, `4` y `5`. La rama `else` atrapa los valores que los patrones no cubren - sin ella, un `int` no emparejado produce en silencio el valor cero.

La misma forma funciona con strings, y la expresión final de la rama emparejada es el valor de todo el `match`:

```v
fn shell(os_name string) string {
    return match os_name {
        'windows' { 'PowerShell' }
        'linux' { 'bash' }
        else { 'unknown' }
    }
}

fn main() {
    println(shell('windows'))
    println(shell('linux'))
    println(shell('plan9'))
}
```
```output
PowerShell
bash
unknown
```

## Emparejar por condiciones

Emparejar `true` convierte `match` en una cadena `if - else if - else`:

```v
fn size(n int) string {
    return match true {
        n > 10 { 'big' }
        n > 3 { 'medium' }
        else { 'small' }
    }
}

fn main() {
    println(size(20))
    println(size(5))
    println(size(1))
}
```
```output
big
medium
small
```

Esta es la forma idiomática de escribir ramas con guarda - una condición por rama, en orden de prioridad.

## Enums

Para un enum, `.variant` es la forma abreviada de `Enum.variant`, y las ramas se leen como una máquina de estados:

```v
enum Direction {
    north
    south
    east
    west
}

fn turn(d Direction) string {
    return match d {
        .north { 'turning north' }
        .south { 'turning south' }
        .east { 'turning east' }
        .west { 'turning west' }
    }
}

fn main() {
    println(turn(.north))
    println(turn(.west))
}
```
```output
turning north
turning west
```

## Tipos suma

Emparejar un tipo suma nombra los tipos de las variantes. Dentro de una rama el valor se estrecha a ese tipo:

```v
type Shape = Circle | Rect

struct Circle {
    radius f64
}

struct Rect {
    w f64
    h f64
}

fn area(s Shape) f64 {
    return match s {
        Circle {
            c := s
            3.14 * c.radius * c.radius
        }
        Rect { s.w * s.h }
    }
}

fn main() {
    println(area(Circle{radius: 2.0}))
    println(area(Rect{w: 2.0, h: 3.0}))
}
```
```output
12.56
6.0
```

Aquí no hay `else`, y el compilador exige que cada variante esté cubierta: una rama faltante es un error, y un `else` innecesario también es un error.

## Opcionales

Un valor opcional se empareja con `none`; todo lo demás va a `else`:

```v
fn maybe(n int) ?int {
    if n > 0 {
        return n
    }
    return none
}

fn main() {
    o := maybe(3)
    match o {
        none { println('none') }
        else { println('some value') }
    }
    if v := maybe(5) {
        println('unwrapped ${v}')
    } else {
        println('none')
    }
}
```
```output
some value
unwrapped 5
```

Dentro de la rama `else`, `o` sigue siendo un `?int` - para usar el valor, desenvuélvelo con `if v := o { ... }` u `or`.

## Profundizando

### Los rangos son inclusivos y usan tres puntos

`1...5` empareja de `1` a `5`. La forma exclusiva `1..5` se rechaza:

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

Los rangos funcionan con `int` y `rune` (y constantes de esos tipos):

```v
fn classify(c rune) string {
    return match c {
        `a`...`z` { 'lower' }
        `A`...`Z` { 'upper' }
        `0`...`9` { 'digit' }
        else { 'other' }
    }
}

fn main() {
    for c in [`q`, `Q`, `5`, `!`] {
        println('${c} ${classify(c)}')
    }
}
```
```output
q lower
Q upper
5 digit
! other
```

### Los matches de enum no se comprueban; los de tipo suma sí

Un `match` sobre un enum compila aunque falte una variante. Si esa variante aparece en tiempo de ejecución, la expresión produce un resultado indefinido - un string vacío en una ejecución, un crash en otra. Lista siempre cada variante o añade `else`.

Un `match` sobre un tipo suma se comprueba en tiempo de compilación, así que el hábito seguro de los enums es innecesario ahí - y `else` está prohibido una vez que todo está cubierto.

### Los arrays se emparejan por contenido

Un patrón puede ser un array, y compara elemento a elemento:

```v
fn main() {
    a := [1, 2]
    b := [1, 2]
    match a {
        b { println('same contents') }
        else { println('different') }
    }
    match [1, 2] {
        [1, 3] { println('wrong') }
        [1, 2] { println('right') }
        else { println('else') }
    }
}
```
```output
same contents
right
```

### Qué no puede ser un patrón

- Literales de struct: `Point{x: 1, y: 2}` es un error de sintaxis en una rama de match. Empareja un campo en su lugar, o usa `if`.
- Un valor dentro de un opcional: `match o { 5 { ... } }` se rechaza con `` match expression with Option type only checks against `none` ``. Desenvuelve primero.
- Ramas `ok` / `err` para resultados: V no tiene tales patrones. Maneja un `!T` con `or { ... }` o `!`.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `1..5` en una rama | `` match only supports inclusive (`...`) ranges `` | Escribe `1...5` |
| Falta una variante de enum sin `else` | Compila; resultado indefinido en tiempo de ejecución | Cubre cada variante o añade `else` |
| Falta una variante del tipo suma | `` match must be exhaustive `` | Añade la rama |
| `else` en un match de tipo suma exhaustivo | `` match expression is exhaustive, `else` is unnecessary `` | Quita `else` |
| Emparejar un opcional contra un valor | `` only checks against `none` `` | Desenvuelve con `if v := o` |
| `ok` / `err` en un match | `` undefined ident: `ok` `` | Usa `or { ... }` o `!` |
| `Point{x: 1}` como patrón | `` invalid expression: unexpected token `{` `` | Empareja `p.x`, o usa `if` |

## Referencia

| Patrón | Empareja |
|---|---|
| `5` | Un valor exacto |
| `1, 2` | Cualquiera de varios valores |
| `1...5` | Un rango inclusivo |
| `'text'` | Un string |
| `.variant` | Una variante de enum |
| `Type { ... }` | Una variante de tipo suma, estrechada |
| `none` | Un opcional vacío |
| `else` | Cualquier cosa no emparejada arriba |
| `match true { cond { ... } }` | Condiciones booleanas |

## Ejercicios

1. Escribe `fn season(month int) string` usando rangos, con `else` para meses inválidos.
2. Empareja un `?string`: imprime `none` para el caso vacío y desenvuelve el valor en otro caso.
3. Extiende `Shape` con una variante `Square` y manéjala tanto en `area` como en un nuevo `match` que no tenga `else`.

## Siguiente

[Structs, Enums y Match](ch06-04-by-example-structs-and-enums.md)
