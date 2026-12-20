# Funciones

Una función es un trozo de trabajo con nombre: dale un nombre, los valores que necesita (parámetros), y lo que devuelve (el tipo de retorno). V tiene funciones simples y métodos sobre tipos - esta página cubre las funciones simples; los métodos están en [Structs](ch05-structs.md).

## Declarar y llamar

```v
fn add(a int, b int) int {
    return a + b
}

fn main() {
    result := add(2, 3)
    println(result)
}
```
```output
5
```

Leyendo la firma de izquierda a derecha: `fn`, el nombre, los parámetros como pares `name type`, y luego el tipo de retorno. `main` es especial: no recibe parámetros y no devuelve nada.

## Los parámetros son inmutables

Como toda variable, un parámetro es de solo lectura salvo que se declare lo contrario:

```v ignore
fn inc(x int) {
    x++ // error: `x` is immutable
}
```

`mut` solo se permite para arrays, interfaces, maps, punteros y structs. Para un número, devuelve el nuevo valor en su lugar:

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

Cuando el argumento es un struct o un array, `mut` permite que la función cambie el valor del llamador - eso se cubre en [Propiedad y Memoria](ch04-ownership-and-memory.md).

## Devolver valores

Una función puede no devolver nada, un valor, o varios:

```v
fn greet(name string) {
    println('Hello, ${name}!')
}

fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    greet('World')
    q, r := divmod(17, 5)
    println('quotient: ${q}, remainder: ${r}')
}
```
```output
Hello, World!
quotient: 3, remainder: 2
```

`(int, int)` es una tupla de tipos de retorno. En el lugar de la llamada puedes desempaquetarlos todos, o descartar uno con `_`:

```v
fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    q, _ := divmod(17, 5)
    println(q)
}
```
```output
3
```

`return` también detiene la función antes de tiempo, lo que a menudo es más claro que anidar:

```v
fn sign(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n > 0 {
        return 'positive'
    }
    return 'zero'
}

fn main() {
    println(sign(-5))
    println(sign(0))
    println(sign(3))
}
```
```output
negative
zero
positive
```

## Funciones variádicas

Un parámetro escrito `...T` acepta cualquier número de argumentos de tipo `T`, ligados como un array:

```v
fn sum(nums ...int) int {
    mut total := 0
    for n in nums {
        total += n
    }
    return total
}

fn main() {
    println(sum(1, 2, 3))
    println(sum(10, 20))
}
```
```output
6
30
```

## Las funciones se elevan (hoisting)

Una función se puede llamar antes de la línea que la declara:

```v
fn main() {
    println(add(2, 3))
}

fn add(a int, b int) int {
    return a + b
}
```
```output
5
```

## Funciones como valores

El tipo de una función se escribe `fn (int) int` - parámetros entre paréntesis, luego el tipo de retorno. Eso hace que las funciones se puedan pasar como cualquier otro valor:

```v
fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn double(x int) int {
    return x * 2
}

fn main() {
    println(apply(double, 21))
    square := fn (x int) int {
        return x * x
    }
    println(apply(square, 7))
}
```
```output
42
49
```

Las funciones anónimas escritas con `fn (...) { ... }` se cubren con más profundidad en [Características Funcionales](ch11-functional-features.md).

## Recursión

Una función puede llamarse a sí misma; el caso base la detiene:

```v
fn fact(n int) int {
    if n <= 1 {
        return 1
    }
    return n * fact(n - 1)
}

fn main() {
    println(fact(5))
}
```
```output
120
```

## Funciones que pueden fallar

Un tipo de retorno `?T` significa "un valor o nada", y `!T` significa "un valor o un error". El llamador debe manejar el fallo antes de usar el valor:

```v ignore
fn parse_port(s string) !int {
    n := s.int()
    if n < 1 || n > 65535 {
        return error('not a port: ${s}')
    }
    return n
}
```

Ese es el tema de [Manejo de Errores](ch09-error-handling.md).

## Profundizando

- Las funciones no tienen valores de parámetro por defecto y V no tiene sobrecarga: cada nombre se declara una vez.
- Todo lo declarado dentro de una función es local a ella; nada escapa excepto por el valor de retorno (o un argumento `mut`).
- `@[inline]` pide al compilador que incruste una función pequeña - una pista para rutas calientes, cubierta en [Rendimiento](ch19-performance-and-benchmarking.md).

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `mut` en un parámetro `int` | Error de compilación: los argumentos mutables solo se permiten para arrays, interfaces, maps, punteros, structs o sus alias | Devuelve el nuevo valor |
| Cambiar un parámetro | Error de compilación: es inmutable | Decláralo `mut` (structs/arrays) o devuelve un valor |
| Olvidar el tipo de retorno | La función no puede devolver un valor | Añade `int`, `string`, ... después de los parámetros |
| Dos funciones con el mismo nombre | Error de compilación | Renombra una |

## Ejercicios

1. Escribe `max(a int, b int) int` sin usar un builtin.
2. Escribe `count_vowels(s string) int`, luego imprímelo para `'naïve'`.
3. Escribe un `fib(n int) int` recursivo y compara `fib(10)` con una versión iterativa.

## Siguiente

[Comentarios](ch03-04-comments.md)
