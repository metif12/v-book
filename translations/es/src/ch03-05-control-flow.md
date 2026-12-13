# Flujo de Control

Los programas deciden y repiten. V tiene tres herramientas para eso: `if`, `for` y `match` (que tiene su propia página en [Enums y Tipos Suma](ch06-enums-and-sum-types.md)).

## If

La condición debe ser un `bool`, las llaves siempre son obligatorias, y los paréntesis de los lenguajes tipo C son opcionales:

```v
fn main() {
    age := 25
    if age >= 18 {
        println('Adult')
    } else if age >= 13 {
        println('Teenager')
    } else {
        println('Minor')
    }
}
```
```output
Adult
```

No hay "truthiness": `if 1 {` o `if 'text' {` no compilan. Compara explícitamente - `if items.len > 0 {` en lugar de `if items.len {`.

## If como expresión

Un `if` produce un valor, así que puede inicializar una variable o estar dentro de otra expresión:

```v
fn main() {
    age := 25
    category := if age >= 18 { 'adult' } else { 'minor' }
    println(category)
    println(if age % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
adult
odd
```

Ambas ramas deben producir el mismo tipo.

## For

V tiene una sola palabra clave de bucle, `for`, con varias formas:

| Forma | Itera sobre |
|---|---|
| `for {}` | siempre - se sale con `break` |
| `for i := 0; i < n; i++ {}` | contador estilo C |
| `for i in 0 .. n {}` | un rango, `n` excluido |
| `for x in arr {}` | valores del array |
| `for i, x in arr {}` | índice y valor del array |
| `for k, v in m {}` | clave y valor del map |

```v
fn main() {
    for i in 0 .. 3 {
        println(i)
    }
    fruits := ['apple', 'banana']
    for i, fruit in fruits {
        println('${i}: ${fruit}')
    }
    m := {'a': 1}
    for k, v in m {
        println('${k}=${v}')
    }
}
```
```output
0
1
2
0: apple
1: banana
a=1
```

`0 .. 3` es `0, 1, 2`: el límite superior no se incluye.

La forma estilo C está ahí cuando necesitas un contador que controlas tú:

```v
fn main() {
    for i := 0; i < 3; i++ {
        println(i)
    }
}
```
```output
0
1
2
```

## Break y continue

`break` sale del bucle, `continue` salta a la siguiente iteración:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    mut total := 0
    for n in nums {
        if n == 4 {
            break
        }
        if n % 2 == 0 {
            continue
        }
        total += n
    }
    println(total)
}
```
```output
4
```

Eso suma 1 y 3, y luego se detiene en 4: el total es 4.

Un bucle infinito con un `break` es una forma normal de escribir "repite hasta":

```v
fn main() {
    mut guard := 0
    for {
        guard++
        if guard == 2 {
            break
        }
    }
    println(guard)
}
```
```output
2
```

## Match

Un `match` elige una rama por valor y se comprueba su exhaustividad sobre enums:

```v
fn main() {
    color := 'blue'
    match color {
        'red' { println('Red!') }
        'blue' { println('Blue!') }
        else { println('Other color') }
    }
}
```
```output
Blue!
```

Consulta [Pattern Matching](ch06-03-pattern-matching.md) para rangos, tipos y tipos suma en patrones.

## El operador `in`

`in` comprueba pertenencia en un array o clave en un map:

```v
fn main() {
    x := 3
    println(x in [1, 2, 3])
    ages := {'ada': 36}
    println('ada' in ages)
    println('bob' in ages)
}
```
```output
true
true
false
```

## Profundizando

- Un rango `a .. b` con `a > b` se ejecuta cero veces, lo que hace `for i in 0 .. n` seguro para `n == 0`.
- El orden de iteración de un map no está garantizado. Ordena las claves si el orden importa.
- `for x in arr` copia cada elemento en `x`. Para cambiar el array mismo, indexa (`for i in 0 .. arr.len { ... arr[i] ... }`) o usa una forma de elemento `mut` - los detalles están en [Colecciones](ch08-collections.md).

## Errores comunes

| Error | Por qué | Solución |
|---|---|---|
| `if x {` con un número | V no tiene truthiness | `if x != 0 {` |
| `if x = 1 {` | `=` asigna; la condición necesita un bool | `if x == 1 {` |
| Esperar que `0 .. 5` incluya 5 | El final es exclusivo | Usa `0 .. 6` |
| Depender del orden del map | El orden de iteración puede cambiar | Ordena las claves |

## Ejercicios

1. Imprime los números pares de 0 a 20 con un bucle de rango.
2. Encuentra el primer número de un array divisible por 7, usando `break`.
3. Reescribe un bucle estilo C como bucle de rango, y explica cuándo sigue siendo necesario el estilo C.

## Siguiente

[Capítulo 4: Propiedad y Memoria](ch04-ownership-and-memory.md)
