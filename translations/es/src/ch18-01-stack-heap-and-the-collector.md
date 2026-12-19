# Stack, Heap and the Collector

Los escalares locales y los structs pequeños viven en el stack. Son baratos: asignar uno es mover el puntero del stack, y liberar uno ocurre automáticamente cuando la función retorna.

La memoria del heap es distinta. Se asigna bajo demanda, se comparte mediante punteros, y se libera por separado. Los strings, arrays y maps se apoyan en el heap, y un struct cuya dirección escapa de una función es promovido al heap por el compilador.

Por eso copiar se comporta distinto para los dos grupos:

```v
struct Point {
mut:
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    mut b := a
    b.x = 99
    println('a.x = ${a.x}, b.x = ${b.x}')

    mut xs := [1, 2, 3]
    mut ys := xs
    ys[0] = 99
    println(xs)
    println(ys)
}
```
```output
a.x = 1, b.x = 99
[99, 2, 3]
[99, 2, 3]
```

Un struct es un valor: `b := a` lo copia, así que `a` no se toca. Una variable de array es una pequeña cabecera que apunta a un buffer compartido: `ys := xs` copia la cabecera, así que ambos nombres ven los mismos elementos. Usa `.clone()` cuando quieras un array independiente.

## El recolector de basura por defecto

Por defecto V incluye un recolector de basura: la memoria del heap a la que ya nada apunta se reclama por ti. Asignas normalmente y nunca llamas `free`:

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

El recolector por defecto es el recolector Boehm-Demers-Weiser (`-gc boehm`). Rastrea lo que el programa todavía puede alcanzar y reclama el resto: la memoria a la que nada apunta se libera, y la memoria todavía alcanzable se conserva, aunque se conserve un poco más de lo estrictamente necesario.

Puedes preguntarle al recolector qué está haciendo. `gc_heap_usage()` devuelve un struct `GCHeapUsage` y `gc_memory_use()` devuelve los bytes en uso:

```v
fn main() {
    mut data := []int{len: 1000, init: 1}
    data << 2
    usage := gc_heap_usage()
    println(usage.heap_size > 0)
    println(usage.total_bytes > 0)
    println(gc_memory_use() > 0)
    gc_collect()
    println(data.len)
}
```
```output
true
true
true
1001
```

El mismo programa compilado con `-gc none` imprime `false` tres veces: sin recolector no hay nada que informar.
