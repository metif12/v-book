# Capítulo 4: Propiedad y Memoria

Todo programa gestiona memoria: crea valores, los usa, y tarde o temprano debe soltarlos. Los lenguajes difieren en quién es responsable de ese último paso. La respuesta de V es segura por defecto - un recolector de basura - con formas explícitas de tomar el control cuando lo necesitas.

Este capítulo construye el modelo mental. Las cinco secciones profundizan:

- [Stack y Heap](ch04-01-stack-and-heap.md) - dónde viven los valores.
- [Recolección de Basura](ch04-02-garbage-collection.md) - la política por defecto para liberar memoria.
- [Autofree](ch04-03-autofree.md) - liberar sin recolector.
- [Referencias](ch04-04-references.md) - cómo se comparten y cambian los valores.
- [Memory Internals](ch04-05-memory-internals.md) - layout, attributes and the collector reference.

## El modelo en una imagen

Tres preguntas cubren todo el capítulo:

1. **¿Dónde vive un valor?** En el stack (rápido, pequeño, liberado al retornar) o en el heap (dinámico, compartido, liberado por una política).
2. **¿Quién libera la memoria del heap?** Por defecto el recolector de basura de Boehm. Puedes elegir `-gc none`, `-prealloc` o `-autofree` en su lugar.
3. **¿Quién puede cambiar un valor?** Solo una variable `mut` o un argumento `mut` - y para un campo de struct, solo un campo declarado `mut`.

## Copiar versus compartir

Los tipos de valor se copian al asignar:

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
    println(a)
    println(b)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 99
    y: 2
}
```

`a` no cambia: `b` es una copia independiente.

Los arrays se comportan distinto - la variable es una cabecera que apunta a un buffer compartido:

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a
    b[0] = 99
    println(a)
}
```
```output
[99, 2, 3]
```

Ambos imprimen `[99, 2, 3]`. Usa `.clone()` cuando quieras un array independiente. [Referencias](ch04-04-references.md) explica los detalles.

## Elegir una política de memoria

| Tu situación | Usa |
|---|---|
| Un programa ordinario, un servidor | El GC por defecto - no hagas nada |
| Una herramienta o job por lotes de corta vida | `-gc none` |
| Trabajo por lotes de una sola vez, monohilo | `-prealloc` |
| No puedes enviar un recolector | `-autofree` |
| Atrapar use-after-move en tiempo de compilación | `-ownership` |
| Quieres probar carreras | El GC por defecto más `-race` |

Los modos se comparan en [Recolección de Basura](ch04-02-garbage-collection.md).

## Nuevo en 0.5.x

V 0.5.2 añadió VGC (un recolector mark-and-sweep concurrente) y el comprobador opcional `-ownership` que rechaza usar un valor después de haber sido movido. Ambos se cubren en [Recolección de Basura](ch04-02-garbage-collection.md).

## Resumen

Ahora conoces la forma de la historia de memoria de V: ubicación en stack y heap, un GC por defecto, modos manuales opcionales, y `mut` controlando qué puede cambiar. En el siguiente capítulo veremos los structs - la forma principal de agrupar datos en V.

## Siguiente

[Capítulo 5: Structs](ch05-structs.md)
