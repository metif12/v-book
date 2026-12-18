# Tipos de Datos

V tiene tipado estático: cada valor tiene un tipo que el compilador conoce antes de que el programa se ejecute. Los tipos deciden qué cabe en una variable, qué significa una operación, y qué errores se atrapan en tiempo de compilación en lugar de en producción.

## Tipos primitivos

| Tipo | Tamaño (bytes) | Rango o significado |
|---|---|---|
| `i8` | 1 | -128 a 127 |
| `i16` | 2 | -32,768 a 32,767 |
| `i32` | 4 | -2^31 a 2^31-1 |
| `i64` | 8 | -2^63 a 2^63-1 |
| `int` | palabra de la plataforma | 8 bytes en 64 bits, 4 en 32 bits |
| `u8` | 1 | 0 a 255 |
| `u16` | 2 | 0 a 65,535 |
| `u32` | 4 | 0 a 2^32-1 |
| `u64` | 8 | 0 a 2^64-1 |
| `f32` | 4 | coma flotante de 32 bits |
| `f64` | 8 | coma flotante de 64 bits |
| `bool` | 1 | `true` o `false` |
| `rune` | 4 | un punto de código Unicode (`u32`) |
| `string` | cabecera | texto UTF-8 |

`i128` y `u128` también existen para enteros de 128 bits.

El código V antiguo usa `byte`; se ha eliminado. Escribe `u8`.

`isize` y `usize` son los nombres antiguos de `int` y `uint`; el V actual los deprecia. Recuerda que `int` es el ancho del puntero del objetivo - usa `i64`/`i32` (o `u64`/`u32`) cuando el tamaño no deba depender del objetivo.

## Enteros

```v
fn main() {
    small := i8(127)
    big := i64(9000000000)
    unsigned := u8(255)
    println('${small} ${big} ${unsigned}')
}
```
```output
127 9000000000 255
```

Un literal por sí solo es un `int`. Convierte con `T(value)` cuando necesites otro ancho:

```v
fn main() {
    n := 42
    wide := i64(n)
    narrow := u8(255)
    println('${n} ${wide} ${narrow}')
}
```
```output
42 42 255
```

## Aritmética de enteros

`/` entre enteros descarta el resto; `%` lo devuelve:

```v
fn main() {
    println(7 / 2)
    println(7 % 2)
}
```
```output
3
1
```

El desbordamiento se envuelve en silencio - no hay pánico:

```v
fn main() {
    x := i64(9223372036854775807)
    println(x + 1)
}
```
```output
-9223372036854775808
```

Ese es el mínimo de `i64`. Revisa tus rangos antes de hacer aritmética con valores que pueden crecer.

## Flotantes

`f64` es el tipo flotante por defecto; `f32` reduce a la mitad la memoria a costa de menos precisión.

```v
fn main() {
    pi := 3.14159
    radius := 2.0
    println(pi * radius * radius)
    println(f64(1) / 3)
}
```
```output
12.56636
0.3333333333333333
```

La coma flotante es una aproximación - nunca compares dos flotantes con `==`.

## Booleanos

```v
fn main() {
    ready := true
    println(!ready)
    println(ready && false)
    println(ready || false)
}
```
```output
false
false
true
```

`&&` y `||` cortocircuitan: el lado derecho no se evalúa cuando el izquierdo ya decide el resultado.

## Strings

Un `string` es una secuencia de bytes UTF-8. Es inmutable, y conoce su propia longitud:

```v
fn main() {
    s := 'héllo'
    println(s.len)      // bytes, not characters
    println(s[0])       // 104: indexing gives a byte (u8)
    println(s.runes())  // the code points
}
```
```output
6
104
[`h`, `é`, `l`, `l`, `o`]
```

`é` es un carácter pero dos bytes, por eso `len` es 6 y `runes()` tiene 5 entradas. Usa `.runes()` cuando te importen los caracteres.

Construye strings con `+`, y añade con `+=` cuando la variable es `mut`:

```v
fn main() {
    name := 'V'
    mut s := 'hello, ' + name
    s += '!'
    println(s)
    println('1 + 1 = ${1 + 1}')
}
```
```output
hello, V!
1 + 1 = 2
```

La interpolación `${...}` funciona dentro de strings entre comillas simples y ejecuta cualquier expresión.

## Runes

Un `rune` es un punto de código Unicode, escrito con acentos graves:

```v
fn main() {
    r := `A`
    println(r)
    println(int(r))
}
```
```output
A
65
```

## La conversión siempre es explícita

V nunca convierte tipos a tus espaldas:

```v ignore
fn main() {
    a := 1
    b := 2.0
    println(a + b) // does not compile: int and f64 do not mix
}
```

Escribe la conversión que quieres:

```v
fn main() {
    println(int(3.9))   // 3: truncates
    println(f64(7) / 2) // 3.5
    println(u8(200))
}
```
```output
3
3.5
200
```

## Tipos compuestos

Los tipos primitivos son las hojas; los capítulos siguientes añaden los contenedores: [arrays, maps y strings](ch08-collections.md), [structs](ch05-structs.md), [enums y tipos suma](ch06-enums-and-sum-types.md).

```v
fn main() {
    numbers := [1, 2, 3]
    println(numbers)
}
```
```output
[1, 2, 3]
```

## Profundizando: tamaños

`sizeof(T)` es una constante de tiempo de compilación. Es útil cuando el tamaño de un tipo importa para la memoria o al hablar con C:

```v
fn main() {
    println(sizeof(int))
    println(sizeof(i64))
    println(sizeof(bool))
    println(sizeof(rune))
}
```
```output
8
8
1
4
```

`int` sigue la palabra de la plataforma, así que aquí es 8 y 4 en una compilación de 32 bits - nunca asumas 4. `bool` es un byte, y `rune` es 4 porque es un `u32`.

## Errores comunes

| Error | Por qué | Solución |
|---|---|---|
| Asumir que `int` es de 32 bits | Es la palabra de la plataforma | Usa `i32` cuando necesites exactamente 4 bytes |
| Contar `'é'.len` como 1 | `len` cuenta bytes | Usa `.runes()` para caracteres |
| `1 + 2.0` | No hay conversión implícita | `f64(1) + 2.0` |
| Comparar flotantes con `==` | Los valores son aproximaciones | Compara con una tolerancia |

## Ejercicios

1. Imprime el tamaño de cada tipo entero con `sizeof`.
2. Convierte `2.99` a `int` y explica el resultado.
3. Imprime la longitud en bytes y el número de runes de `'naïve'`.

## Siguiente

[Funciones](ch03-03-functions.md)
