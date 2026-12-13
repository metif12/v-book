# Stack y Heap

Todo valor que crea un programa vive en algún lugar de la memoria. V usa dos regiones para eso, y la diferencia explica la mayor parte de lo que significa "gestión de memoria": el **stack** es rápido, pequeño y automático; el **heap** es grande, flexible y necesita una política para liberarse.

## El stack

Cada llamada a función obtiene un marco en el stack que contiene sus variables locales y la dirección de retorno. El stack crece y se encoge a medida que ocurren llamadas, y un marco se libera en el instante en que su función retorna - sin contabilidad, sin recolector.

Qué vive ahí: valores cuyo tamaño se conoce en tiempo de compilación - números, booleanos, runes, valores de struct, arrays de tamaño fijo, punteros.

```v
struct Point {
    x int
    y int
}

fn main() {
    n := 42
    p := Point{x: 1, y: 2}
    println('${n} ${p}')
}
```
```output
42 Point{
    x: 1
    y: 2
}
```

## El heap

El heap es para cosas cuyo tamaño o vida no se conocen cuando la función se compila: un array que crece, un string construido en tiempo de ejecución, datos devueltos por una función y usados después de que su marco desapareció.

```v
fn main() {
    mut big := []int{}
    for i in 0 .. 1000 {
        big << i
    }
    println(big.len)
}
```
```output
1000
```

Asignar en el heap es más lento que un simple ajuste del stack, y - esta es la parte importante - algo tiene que decidir cuándo se libera la memoria de nuevo. Ese es el trabajo del [recolector de basura](ch04-02-garbage-collection.md), de [autofree](ch04-03-autofree.md), o tuyo.

## Una variable no es los datos

Para tipos dinámicos la variable guarda una pequeña cabecera - puntero, longitud, capacidad - mientras los elementos viven en un buffer del heap. Copiar la variable copia la cabecera, no el buffer:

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

Ambos nombres ven `[99, 2, 3]`. [Referencias](ch04-04-references.md) profundiza en qué se comparte y qué se copia.

## Valores que escapan

Un valor que debe sobrevivir a su función no puede quedarse en el marco de stack de esa función, así que V lo pone en el heap:

```v
fn make() []int {
    mut v := []int{}
    v << 1
    v << 2
    return v
}

fn main() {
    println(make())
}
```
```output
[1, 2]
```

## No colocas los valores tú mismo

No hay `new` ni `malloc` en el código V normal. El compilador decide dónde va un valor; tú eliges la *política* de memoria (modo de GC) y, cuando lo necesitas, pides una dirección con `&`.

## Profundizando

- El stack es pequeño (unos pocos megabytes como máximo) y el heap está limitado por la máquina. La recursión profunda hace crecer el stack; los datos grandes pertenecen al heap.
- `unsafe { &x }` te entrega la dirección de un valor del stack. Esa dirección solo es válida mientras vive el marco - nunca la devuelvas.
- `v -stats run main.v` informa de las asignaciones, que es la forma honesta de ver si una ruta caliente está cargada de heap antes de optimizarla.

## Referencia

| | Stack | Heap |
|---|---|---|
| Tamaño | Pequeño, fijo por marco | Grande, crece bajo demanda |
| Velocidad | Muy rápido | Más lento |
| Se libera | Automáticamente al retornar | Por el modo de GC, autofree o tú |
| Contiene | Números, bools, runes, structs, arrays fijos, punteros | Buffers de arrays, tablas de maps, strings, valores que escapan |
| Compartido entre llamadas | No | Sí, mediante cabeceras y punteros |

## Ejercicios

1. Predice dónde viven `x := 5`, `[2]int{}` y `[1, 2, 3]`, luego explica cada uno.
2. Escribe una función que devuelva un string construido localmente, y explica por qué el string sobrevive al retorno.

## Siguiente

[Recolección de Basura](ch04-02-garbage-collection.md)
