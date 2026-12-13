# Enums

Un enum es un tipo con un conjunto fijo de valores con nombre. Convierte un conjunto de constantes en un tipo que el compilador puede comprobar, así que a una función que recibe un `Color` no se le puede pasar un día de la semana. Cada variante tiene un valor entero por debajo, lo que hace a los enums baratos, hasheables y fáciles de convertir.

## Declarar un enum

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

Dentro de una rama `match`, `.up` significa `Direction.up` - el tipo ya se conoce por el valor que se compara. La forma abreviada también funciona en asignaciones cuando el tipo destino se conoce (`steps = .left`).

## Valores y conversión

Por defecto la primera variante es `0` y cada siguiente es uno más, así que un enum se convierte a `int`:

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

Después de un valor explícito, la numeración continúa desde él:

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b` es `0` (uno después de `-1`) y `d` es `11` (uno después de `10`).

`E.from(n)` va en la otra dirección y devuelve un resultado, porque no todo entero es una variante:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

`from` falla con `invalid value` para un número fuera de rango.

## `str()` y nombres personalizados

`str()` devuelve el identificador de la variante como string, y `println` lo usa:

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

Definir tu propio método `str()` reemplaza ese comportamiento por defecto:

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## Tipos enteros subyacentes

Por defecto el tipo subyacente es `int`. `as` elige uno más estrecho, lo que reduce el tamaño del valor:

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## Enums de banderas

`@[flag]` convierte las variantes en banderas de bits - valores `1`, `2`, `4`, ... - así que se combinan con `|` y se prueban con `&` o `.has()`:

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

Las banderas son ideales para conjuntos de opciones que viajan como un solo entero.

## Enums como claves de map

Los enums son hasheables, así que funcionan bien como claves de map - una tabla de estados, o una etiqueta por opción:

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## Profundizando

### Los valores deben ser únicos

Dos variantes con el mismo valor son un error de compilación:

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

El compilador sugiere `@[_allow_multiple_values]` cuando los duplicados son deliberados - por ejemplo alias del mismo estado - pero úsalo con moderación, porque `str()` y `from()` solo pueden nombrar uno de los duplicados.

### Solo se define la igualdad

`==` y `!=` funcionan en enums; el orden no:

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

Convierte con `int()` cuando necesites comparar o hacer aritmética.

### Convertir un entero a un enum es inseguro

`E.from(n)` se comprueba; una conversión cruda no, y V te exige que lo digas:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### Los matches de enum no se comprueban por exhaustividad

A diferencia de un match sobre un tipo suma, un match sobre un enum no tiene que cubrir cada variante. Si el valor no cae en ninguna rama, el resultado es indefinido - a menudo el valor cero, a veces peor. Cubre siempre cada variante, o añade `else`.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Dos variantes con el mismo valor | `` enum value `1` already exists `` | Dale a cada una un valor único, o activa `@[_allow_multiple_values]` |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | Compara `int(a) < int(b)` |
| `Color(2)` sin `unsafe` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | Usa `Color.from(2)` |
| Un `match` no exhaustivo sobre un enum | Compila; los valores no emparejados producen un resultado indefinido | Lista cada variante o añade `else` |
| Esperar que `str()` devuelva una etiqueta personalizada | Devuelve el identificador salvo que lo sobrescribas | Define `fn (e E) str() string` |

## Referencia

| Forma | Significado |
|---|---|
| `enum E { a b c }` | Variantes con valores `0`, `1`, `2` |
| `enum E { a = 10 b }` | Valores explícitos y continuados |
| `enum E as u8` | Tipo entero subyacente más estrecho |
| `@[flag] enum E` | Banderas de bits: `1`, `2`, `4`, ... |
| `E.a` / `.a` | Variante calificada / abreviada |
| `int(e)` | El entero subyacente |
| `e.str()` | El nombre de la variante, o tu sobrescritura |
| `E.from(n)` | `!E` desde un entero |
| `unsafe { E(n) }` | Conversión sin comprobar desde un entero |

## Ejercicios

1. Modela un semáforo como enum con un método `next()` que cicle rojo, verde, amarillo.
2. Escribe un enum para los días de la semana con un método `is_weekend() bool`.
3. Dale a un enum `@[flag]` de permisos los valores `read`, `write`, `exec`; combina dos y prueba cada uno con `has()`.

## Siguiente

[Tipos Suma](ch06-02-sum-types.md)
