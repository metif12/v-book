# Apéndice B: Operadores

V tiene el conjunto de operadores que esperas de un lenguaje de la familia C, con algunas reglas propias: las operaciones no convierten tipos implícitamente, y `&&`/`||` cortocircuitan.

## Aritmética

```v
fn main() {
    println(1 + 2 * 3)
    println(7 / 2)
    println(7 % 2)
    println(2 ** 10)
}
```
```output
7
3
1
1024
```

| Operador | Significado |
|---|---|
| `+` | Suma (también concatenación de strings) |
| `-` | Resta |
| `*` | Multiplicación |
| `/` | División - trunca para enteros |
| `%` | Resto (módulo) |
| `**` | Potencia (nuevo en 0.5.x) |

Los operandos deben compartir tipo: `1 + 2.0` no compila. Convierte explícitamente (`f64(1) + 2.0`).

## Strings

```v
fn main() {
    name := 'V'
    mut s := 'Hello, ' + name
    s += '!'
    println(s)
}
```
```output
Hello, V!
```

`+` concatena strings; `+=` añade. No hay operador de repetición de strings.

## Comparación

| Operador | Significado |
|---|---|
| `==` | Igual |
| `!=` | Distinto |
| `<` | Menor que |
| `>` | Mayor que |
| `<=` | Menor o igual |
| `>=` | Mayor o igual |

Las comparaciones devuelven `bool` y requieren operandos comparables del mismo tipo.

## Lógicos

```v
fn boom() bool {
    println('boom')
    return true
}

fn main() {
    println(1 < 2)
    println(1 == 2)
    println(false && boom())
    println(true || boom())
}
```
```output
true
false
false
true
```

| Operador | Significado |
|---|---|
| `&&` | AND lógico |
| `\|\|` | OR lógico |
| `!` | NOT lógico |

`boom()` nunca se ejecuta: el operando izquierdo ya decide el resultado. Eso es el cortocircuito.

## Bit a bit

```v
fn main() {
    println(10 & 6)
    println(10 | 6)
    println(10 ^ 6)
    println(~10)
    println(1 << 4)
    println(16 >> 2)
}
```
```output
2
14
12
-11
16
4
```

| Operador | Significado |
|---|---|
| `&` | AND bit a bit |
| `\|` | OR bit a bit |
| `^` | XOR bit a bit |
| `~` | NOT bit a bit |
| `<<` | Desplazamiento a la izquierda |
| `>>` | Desplazamiento a la derecha |

Estos funcionan con tipos enteros.

## Asignación

```v
fn main() {
    mut x := 10
    x += 5
    x -= 3
    x *= 2
    x /= 4
    x %= 4
    println(x)
    mut bits := 12
    bits &= 10
    bits |= 1
    bits ^= 15
    bits <<= 2
    bits >>= 1
    println(bits)
}
```
```output
2
12
```

| Operador | Significado |
|---|---|
| `=` | Asigna a una variable existente |
| `:=` | Declara e inicializa |
| `+=` `-=` `*=` `/=` `%=` | Aritmética y asigna |
| `&=` `\|=` `^=` `<<=` `>>=` | Bits y asigna |

## Incremento y decremento

`++` y `--` son sentencias, no expresiones:

```v
fn main() {
    mut i := 0
    i++
    i++
    i--
    println(i)
}
```
```output
1
```

## Pertenencia y rango

```v
fn main() {
    println(3 in [1, 2, 3])
    println('a' in {'a': 1})
    for i in 0 .. 3 {
        println(i)
    }
}
```
```output
true
true
0
1
2
```

| Operador | Significado |
|---|---|
| `in` | Pertenencia en un array o map |
| `is` | Comprobación de tipo (interfaces y tipos suma) |
| `..` | Rango, límite superior excluido |

## Precedencia en la práctica

Cuando dudes, añade paréntesis. Estas expresiones muestran cómo las agrupa realmente V - los valores impresos son la respuesta:

```v
fn main() {
    println(1 + 2 * 3)
    println(1 << 2 + 1)
    println(1 & 3 == 3)
    println(true || false && false)
}
```
```output
7
5
false
true
```

## No son operadores

V no tiene ternario `? :` - usa una expresión `if` en su lugar:

```v
fn main() {
    n := 5
    println(if n % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
odd
```

`&` (dirección) y `*` (desreferencia) se cubren en [Referencias](ch04-04-references.md).

## Siguiente

[Apéndice C: Referencia de Sintaxis de V](appendix-c-syntax-reference.md)
