# Capítulo 13: Características Funcionales

V no es un lenguaje funcional, pero toma prestadas las partes que hacen el código más corto: las funciones son valores, se pueden pasar a otras funciones, y pueden llevar variables del ámbito donde se escribieron.

## Las funciones son valores

Un tipo función se escribe como su firma - `fn (int) int` es "una función que toma un `int` y devuelve un `int`":

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## Funciones anónimas

Un literal de función no tiene nombre:

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```

## Las closures capturan copias

Una closure es una función que usa variables de fuera. V exige listarlas entre corchetes después de `fn`:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

La captura es una **copia**. `inc` posee su propio `count` y lo incrementa, por eso imprime 1 y 2 - mientras `count` en `main` sigue en 0. Capturar no comparte estado de vuelta.

Una closure que se devuelve mantiene viva su copia capturada:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```

## Métodos de arrays

Los arrays aceptan funciones, lo que cubre la mayor parte de lo que de otro modo escribirías como un bucle:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    doubled := nums.map(fn (x int) int {
        return x * 2
    })
    println(doubled)
    evens := nums.filter(fn (x int) bool {
        return x % 2 == 0
    })
    println(evens)
    println(nums.any(fn (x int) bool {
        return x > 4
    }))
    println(nums.all(fn (x int) bool {
        return x > 0
    }))
}
```
```output
[2, 4, 6, 8, 10]
[2, 4]
true
true
```

## Ordenar con un comparador

`sort()` ordena elementos comparables; `sort_with_compare` te deja decidir. El comparador recibe punteros y devuelve negativo, cero o positivo:

```v
fn main() {
    mut nums := [3, 1, 2]
    nums.sort()
    println(nums)
    nums.sort_with_compare(fn (a &int, b &int) int {
        return *b - *a
    })
    println(nums)
}
```
```output
[1, 2, 3]
[3, 2, 1]
```

## Profundizando

- No hay `reduce` en arrays - usa un bucle o tu propio helper.
- La lista de captura es obligatoria: usar una variable externa sin listarla es un error de compilación.
- Las capturas son copias, así que para compartir estado captura algo tipo referencia (un array o un map) o usa un struct con métodos.
- Los tipos función funcionan como parámetros, campos de struct y tipos de retorno - así se construyen los callbacks.
- Los valores capturados de una closure viven tanto como la closure misma, incluso después de que retorne la función que la creó.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Usar una variable externa sin listarla | Error de compilación: must be explicitly listed as inherited variable | Escribe `fn [x] () { ... }` |
| Esperar que una captura escriba de vuelta | La variable externa no cambia | Devuelve el valor, o captura un contenedor compartido |
| Llamar `nums.reduce(...)` | Función desconocida | Usa un bucle |
| El comparador recibe `int` en lugar de `&int` | Incompatibilidad de tipos | Usa `fn (a &int, b &int) int` |

## Referencia

| Forma | Significado |
|---|---|
| `fn (int) int` | Un tipo función |
| `fn (x int) int { ... }` | Una función anónima |
| `fn [x, mut y] () { ... }` | Una closure con capturas |
| `arr.map(fn (x T) U { ... })` | Transforma cada elemento |
| `arr.filter(fn (x T) bool { ... })` | Conserva los elementos que coinciden |
| `arr.any(...)` / `arr.all(...)` | ¿Coincide uno / coinciden todos? |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | Orden personalizado |

## Ejercicios

1. Escribe `fn apply_all(xs []int, f fn (int) int) []int` que aplique `f` sobre el array.
2. Construye una closure contador y explica por qué la variable externa no cambia.
3. Ordena un array de strings por longitud con `sort_with_compare`.

## Siguiente

[Capítulo 14: Concurrencia](ch14-concurrency.md)
