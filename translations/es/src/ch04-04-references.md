# Referencias

Una referencia - escrita `&T` - es un valor que apunta a otro valor. Tiene dos usos cotidianos: evitar copiar datos grandes, y permitir que una función cambie el valor de su llamador.

## Direcciones y desreferencia

`&x` es la dirección de `x`; `*p` lee el valor en la dirección `p`:

```v
struct Point {
    x int
    y int
}

fn main() {
    x := 42
    p := &x
    println(*p)      // * reads through the pointer
    pt := Point{x: 1, y: 2}
    q := &pt
    println(q.x)     // fields are dereferenced automatically
    println((*q).y)  // the explicit form
}
```
```output
42
1
2
```

`p` es un `&int` y `q` es un `&Point`. El tipo dice qué hay al otro lado.

## Referencias como parámetros

Un parámetro puntero evita copiar un struct grande. Para cambiar el valor detrás de él, tanto el parámetro como el argumento deben marcarse `mut`:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c &Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut &c)
    println(c.n)
}
```
```output
1
```

La forma habitual es la misma idea sin escribir `&` en la llamada: un parámetro de struct `mut` se pasa por referencia de todos modos:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut c)
    println(c.n)
}
```
```output
1
```

`mut` solo se permite para arrays, interfaces, maps, punteros, structs y sus alias. Un número no se puede pasar como mutable - devuelve el nuevo valor:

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

## Los arrays ya son tipo referencia

Una variable de array guarda una cabecera que apunta a su buffer, así que una función con un parámetro de array `mut` cambia los elementos del llamador:

```v
fn modify(mut arr []int) {
    arr << 42
}

fn main() {
    mut data := [1, 2, 3]
    modify(mut data)
    println(data)
}
```
```output
[1, 2, 3, 42]
```

## Métodos con receptores puntero

Los métodos son funciones con un receptor; `mut` en el receptor funciona igual (consulta [Structs](ch05-structs.md)):

```v
struct Counter {
mut:
    n int
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{}
    c.inc()
    println(c.n)
}
```
```output
1
```

## Tiempos de vida: una referencia no debe sobrevivir a su valor

Una referencia solo es válida mientras el valor al que apunta está vivo. Devolver la dirección de una variable local es un bug - el marco desapareció cuando el llamador la lee:

```v ignore
fn bad() &int {
    x := 42
    return &x // the frame dies: this address is stale
}
```

V no tiene anotaciones de tiempos de vida al estilo de Rust; comprueba lo que puede en tiempo de compilación, y el resto es responsabilidad tuya.

## Profundizando

- La dirección de una local es una dirección de stack. `&x` se permite en código seguro, pero guardarla más allá de la vida de la variable no es seguro.
- La aritmética de punteros (`p + 1`) solo está disponible dentro de `unsafe` - consulta [Capítulo 12: Características Avanzadas](ch12-advanced-features.md).
- La interoperabilidad con C pasa punteros crudos (`voidptr`) a través de la frontera; las reglas para mantenerlos vivos están en [Interoperabilidad con C](ch15-c-interop.md).

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `fn f(mut x int)` | Error de compilación: los argumentos mutables solo se permiten para arrays, interfaces, maps, punteros, structs o sus alias | Devuelve el nuevo valor |
| `bump(c)` para `fn bump(mut c Counter)` | Error de compilación: el argumento no es mutable | Llama `bump(mut c)` |
| Leer a través de un puntero obsoleto | Comportamiento indefinido | Mantén vivo al dueño |
| Esperar que `&` copie | Apunta; no clona | Usa `.clone()` para una copia |

## Referencia

| Forma | Significado |
|---|---|
| `&x` | Dirección de `x` |
| `p := &T{}` | Puntero a un nuevo valor de struct |
| `*p` | El valor al que apunta `p` |
| `p.field` | Acceso a campo a través de un puntero (desreferencia automática) |
| `fn f(x &T)` | Leer a través de un puntero |
| `fn f(mut x &T)` + `f(mut &x)` | Cambiar a través de un puntero |
| `fn f(mut x T)` + `f(mut x)` | La forma habitual de cambiar un argumento struct |

## Ejercicios

1. Escribe `fn swap(mut a int, mut b int)` - luego explica por qué no compila, y escribe `swap(a int, b int) (int, int)` en su lugar.
2. Haz un struct `Counter` con métodos `inc()` y `reset()` y llama a ambos.
3. Predice qué imprime `println(*q)` para un `&Point` - luego compruébalo.

## Siguiente

[Memory Internals](ch04-05-memory-internals.md)
