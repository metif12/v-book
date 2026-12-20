# Capítulo 8: Colecciones

La mayoría de los programas son en su mayor parte colecciones: una lista de filas, una tabla de búsqueda, un texto. V tiene tres que usarás a diario - arrays, maps y strings - más los módulos de la biblioteca estándar que las extienden. Este capítulo es el recorrido; las tres páginas siguientes son la referencia.

## Lo básico

### Arrays

```v
fn main() {
    mut nums := [1, 2, 3]
    nums << 4
    println(nums)
    println(nums.len)
    println(nums#[-1])
}
```
```output
[1, 2, 3, 4]
4
4
```

Los arrays están ordenados y se indexan. `<<` añade, `.len` cuenta, y `#[-1]` lee desde el final. Consulta [Arrays](ch08-01-arrays.md).

### Maps

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Ada']++
    println(ages['Ada'])
    println(ages.len)
    println('Ada' in ages)
}
```
```output
37
1
true
```

Los maps son tablas de búsqueda por clave. Una clave ausente se lee como el valor cero del tipo de valor, `in` prueba pertenencia, y el orden de iteración no es algo de lo que depender. Consulta [Maps](ch08-02-maps.md).

### Strings

```v
fn main() {
    s := 'Hello, World!'
    println(s.len)
    println(s.contains('World'))
    println(s.to_upper())
    println(s.split(', '))
}
```
```output
13
true
HELLO, WORLD!
['Hello', 'World!']
```

Los strings son texto UTF-8 inmutable. `.len` cuenta bytes, indexar devuelve bytes, y los métodos devuelven strings nuevos en lugar de cambiar el original. Consulta [Strings](ch08-03-strings.md).

## Las tres páginas

| Página | Tipo | Úsalo para |
|---|---|---|
| [Arrays](ch08-01-arrays.md) | `[]T`, `[N]T` | Secuencias ordenadas, stacks, buffers |
| [Maps](ch08-02-maps.md) | `map[K]V` | Búsqueda por clave, conteo, agrupación |
| [Strings](ch08-03-strings.md) | `string` | Texto, análisis, construcción de salida |
| [Colecciones](ch08-04-by-example-collections.md) | |

## Profundizando

- **Los tres usan `.len`.** Es un campo del valor, no una llamada a método.
- **Los arrays y maps son tipo referencia; los strings son inmutables.** Una variable de array o map apunta a datos compartidos, así que las copias necesitan cuidado (`.clone()` cuando quieras independencia). Un string se puede compartir libremente porque nadie puede cambiarlo en el sitio.
- **Indexar falla de forma distinta.** Un índice de array fuera de rango entra en pánico; una clave de map ausente devuelve el valor cero (o entra en pánico con `!`); un índice de string es un byte.
- **`or` es el idioma para "quizá falta".** `m[k] or { default }` para maps, `s.index(x) or { -1 }` para métodos de string que devuelven opcionales.
- **V reciente: `byte` ya no existe.** Usa `u8` - es lo que devuelve el indexado de strings.
- **V reciente: el indexado negativo es `a#[-1]`.** `a[-1]` simple es un error de compilación.
- **Nunca dependas del orden de un map.** Ordena las claves cuando la salida deba ser estable.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `a[-1]` | `negative index -1` | `a#[-1]` |
| Esperar que `b := a` copie un array | Ambos nombres comparten el buffer | `a.clone()` |
| `for v in m` sobre un map | Error de compilación | `for k, v in m` |
| Imprimir un map y esperar orden | Orden no especificado | Ordena las claves |
| Tratar `s[0]` como un carácter | Es un byte `u8` | `s.runes()[0]` para un rune |
| Tratar `s.len` como caracteres | Bytes, no runes | `s.runes().len` |
| `byte(...)` | `unknown function: byte` | `u8(...)` |

## Referencia

| Operación | Array | Map | String |
|---|---|---|---|
| Longitud | `a.len` | `m.len` | `s.len` (bytes) |
| Leer | `a[i]` | `m[k]` (cero si falta) | `s[i]` (`u8`) |
| Escribir | `a[i] = v` | `m[k] = v` | No permitido |
| Añadir | `a << v` | - | `s += t` |
| Pertenencia | `a.contains(v)` | `k in m` | `s.contains(t)` |
| Iterar | `for v in a` | `for k, v in m` | `for r in s.runes()` |
| Copiar | `a.clone()` | `m.clone()` | Compartir es seguro |

## Ejercicios

1. Cuenta cuántas veces aparece cada palabra en una frase, usando un map.
2. Invierte un array en el sitio sin usar `reverse_in_place`.
3. Toma un string, divídelo en palabras, y recompónlo con cada palabra capitalizada.

## Siguiente

[Capítulo 9: Manejo de Errores](ch09-error-handling.md)
