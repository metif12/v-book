# Capítulo 18: Gestión de Memoria en Profundidad

Todo valor de un programa vive en algún lugar: en el marco de stack de una función, o en el heap donde puede sobrevivir al marco que lo creó. Quién libera después la memoria del heap - un recolector de basura, el compilador, o tú - es la elección de la que trata este capítulo. La respuesta por defecto de V sirve para casi todo programa; el resto de este capítulo es para los casos en que necesitas otra.

## Lo básico

### Stack y heap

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

### El recolector de basura por defecto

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

### Apagar el recolector: `-gc none`

`-gc none` desactiva el recolector por completo. La memoria permanece asignada hasta que la liberes o el proceso salga:

```v
fn main() {
    mut data := []int{len: 1000, init: 0}
    for i in 0 .. 1000 {
        data[i] = i * 2
    }
    println(data[500])
    unsafe {
        data.free()
    }
}
```
```output
1000
```

Para una herramienta de corta vida - un compilador, un conversor, un script - esto suele ser una ganancia: sin rastreo, sin pausas, y el sistema operativo reclama todo al salir. Para un programa de larga vida es una fuga a menos que liberes con cuidado.

`free()` funciona sobre punteros y sobre los contenedores integrados. Pertenece a un bloque `unsafe` - el compilador advierte cuando se llama fuera de uno:

```bash
v -gc none main.v
```

### Autofree

`-autofree` hace que el compilador inserte llamadas a `free` donde termina la vida de un valor, así menos objetos llegan al recolector:

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data
}

fn main() {
    result := build(4)
    println(result)
}

// v -autofree main.v
```
```output
[0, 1, 2, 3]
```

El compilador libera lo que puede probar que está muerto y deja el resto al GC, así que autofree no es un interruptor que elimina el recolector - es un complemento. Sigue marcado como trabajo en curso; el recolector por defecto sigue siendo la elección segura. `-manualfree` desactiva las liberaciones insertadas, por compilación o por función con `@[manualfree]`.

### Asignación en arena: `-prealloc`

`-prealloc` asigna de arenas grandes y las libera en bloque. Está pensado para programas de corta vida, monohilo, estilo lote - el mismo nicho que `-gc none`, sin las liberaciones manuales:

```v
fn main() {
    $if prealloc {
        println('arena allocation')
    } $else {
        println('default allocation')
    }
}
```
```output
default allocation
```

`v -prealloc run main.v` imprime `arena allocation`. La condición `$if prealloc` permite que el código de biblioteca se adapte al modo.

Para arenas con ámbito dentro de un programa, importa el módulo `arena`. Mientras una arena está empujada en un hilo, las asignaciones de ese hilo vienen de ella y se liberan juntas:

```v
import arena

fn main() {
    mut a := arena.new()
    mut results := []string{}
    for i in 0 .. 3 {
        a.push()
        s := 'iteration ${i}: ' + 'x'.repeat(i)
        a.pop()
        results << s.clone()
        a.reset()
    }
    a.free()
    println(results)
}
```
```output
['iteration 0: ', 'iteration 1: x', 'iteration 2: xx']
```

El `clone()` copia cada resultado fuera de la arena antes de que `reset()` reutilice su memoria. Las arenas mantienen acotada la memoria en programas de larga vida compilados con `-gc none`.

## Profundizando

### VGC: el recolector propio de V

V también incluye su propio recolector, escrito en V: `-gc vgc`. Es un recolector mark-and-sweep tricolor concurrente con marcado paralelo y asignación por clases de tamaño, y como es código V más una pequeña cabecera de plataforma, también funciona al compilar cruzado. Se selecciona explícitamente:

```v
fn main() {
    $if vgc ? {
        println('using VGC')
    } $else {
        println('using another mode')
    }
}
```
```output
using another mode
```

Boehm sigue siendo el valor por defecto; `-gc vgc` es la opción. Los modos disponibles se listan en la referencia.

### Comprobación de propiedad: `-ownership`

V tiene un sistema de propiedad opcional, inspirado en Rust, que atrapa use-after-move en tiempo de compilación. Está apagado por defecto y se activa con `-ownership`. Rastrea valores propios - strings creados con `.to_owned()` o `.clone()`, y agregados que contienen campos propietarios - y rechaza usar uno después de haber sido movido:

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

Asignar un valor propio lo mueve; pasarlo a una función por valor también lo mueve. `.clone()` crea en cambio una copia independiente, y `&` presta sin mover:

```v
fn length(s &string) int {
    return s.len
}

fn main() {
    s := 'hello'
    n := length(&s)
    println(n)
    println(s)
}
```
```output
5
hello
```

El modo ownership define una bandera de compilación `ownership`, así que el código puede adaptarse:

```v
fn main() {
    $if ownership ? {
        println('ownership checking on')
    } $else {
        println('ownership checking off')
    }
}
```
```output
ownership checking off
```

Es un comprobador, no un reemplazo del recolector: un programa se puede compilar con `-ownership` y cualquier modo de GC. Ejecútalo sobre un programa que ya funciona, y arregla lo que informe - o déjalo apagado, que es lo que hace la mayoría.

### Disposición de structs: `sizeof`, empaquetado y colocación en heap

`sizeof` y `__offsetof` exponen lo que el compilador decidió sobre un tipo:

```v
struct Mixed {
    a u8
    b int
    c f64
}

fn main() {
    println(sizeof(int))
    println(sizeof(u8))
    println(sizeof(bool))
    println(sizeof(f64))
    println(sizeof(string))
    println(sizeof([]int))
    println(sizeof(Mixed))
    println(__offsetof(Mixed, a))
    println(__offsetof(Mixed, b))
    println(__offsetof(Mixed, c))
}
```
```output
8
1
1
8
24
48
24
0
8
16
```

Estos números son para una compilación de 64 bits. Un struct se rellena para que cada campo empiece en un desplazamiento alineado - por eso `Mixed` es más grande que la suma de sus campos. `@[packed]` elimina el relleno cuando el tamaño importa más que la velocidad:

```v
@[packed]
struct Packed {
    a u8
    b int
}

struct Normal {
    a u8
    b int
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Normal))
}
```
```output
9
16
```

`@[heap]` es la otra dirección: le dice al compilador que asigne siempre un struct en el heap, lo que importa cuando una referencia a él debe sobrevivir a la función que lo creó:

```v
@[heap]
struct Node {
mut:
    value int
}

fn make_node(value int) &Node {
    return &Node{value: value}
}

fn main() {
    node := make_node(7)
    println(node.value)
}
```
```output
7
```

### Struct de arrays: `@[soa]`

Para datos que se escanean campo por campo - partículas, entidades, columnas de una tabla - un array de structs desperdicia caché: cada elemento arrastra todos sus campos. `@[soa]` hace que el backend de C genere un tipo compañero struct-de-arrays para un struct: un array por campo, más `len` y `cap`, con `_new`, `_push`, `_get`, `_free` y helpers relacionados. El compañero es un tipo a nivel de C, así que lo alcanzas mediante interoperabilidad con C:

```v
@[soa]
struct Particle {
    id   int
    name string
}

@[typedef]
struct C.Particle_SOA {
    len  int
    cap  int
    id   &int
    name &string
}

fn C.Particle_SOA_new(int, int) C.Particle_SOA
fn C.Particle_SOA_push(&C.Particle_SOA, Particle)
fn C.Particle_SOA_get(C.Particle_SOA, int) Particle
fn C.Particle_SOA_free(&C.Particle_SOA)

fn main() {
    mut soa := C.Particle_SOA_new(0, 2)
    for i in 0 .. 5 {
        C.Particle_SOA_push(&soa, Particle{id: i * 10, name: 'p' + i.str()})
    }
    last := C.Particle_SOA_get(soa, 4)
    println('${soa.len}:${soa.cap}:${last.id}:${last.name}')
    C.Particle_SOA_free(&soa)
    println('${soa.len}:${soa.cap}')
}
```
```output
5:8:40:p4
0:0
```

Recorrer cada `id` toca solo el array `id` - ese es el punto de la disposición.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Usar `byte` | `byte(65)` es `unknown function: byte` | Usa `u8`; `sizeof(u8) == 1` |
| `-gc none` en un programa de larga vida | La memoria crece sin límite | Mantén el recolector, usa `-autofree`, o libera a mano |
| `-prealloc` en un servidor | Las arenas se liberan en bloque, no por petición | Usa el recolector o arenas con ámbito de `arena` |
| Pasar un string propio dos veces con `-ownership` | Error de compilación: use of moved value | `.clone()` o pasa `&s` |
| Usar un valor después de `free()` | Comportamiento indefinido - la memoria puede reutilizarse | Libera solo lo que ya no usas |
| Esperar que la asignación de `[]int` copie | Ambos nombres comparten el buffer | Llama `.clone()` |
| Imprimir una dirección como si fuera estable | Cambia entre ejecuciones y compilaciones | Nunca compares direcciones impresas |

## Referencia

### Banderas de recolector y memoria

| Bandera | Efecto |
|---|---|
| (por defecto) / `-gc boehm` | Recolector conservador Boehm |
| `-gc boehm_full`, `-gc boehm_incr` | Recolección completa / incremental-generacional |
| `-gc boehm_full_opt`, `-gc boehm_incr_opt` | Variantes optimizadas de las dos |
| `-gc boehm_leak` | Modo de detección de fugas para `gc_check_leaks()` |
| `-gc none` | Sin recolector; libera a mano o deja que el SO limpie |
| `-gc vgc` | Recolector mark-and-sweep concurrente propio de V |
| `-autofree` | Inserta liberaciones donde mueren los valores |
| `-manualfree` | No las inserta |
| `-prealloc` | Asignación en arena para programas por lotes de corta vida |
| `-ownership` | Comprobación de move/borrow en tiempo de compilación |
| `-race` | Detector de carreras; no usa GC ni `-prealloc` |

### Atributos de asignación

| Atributo | Efecto |
|---|---|
| `@[heap]` | Asigna siempre el struct en el heap |
| `@[packed]` | Elimina el relleno entre campos |
| `@[soa]` | Genera un tipo compañero struct-de-arrays |

### Funciones en tiempo de ejecución

| Función | Significado |
|---|---|
| `gc_collect()` | Ejecuta una recolección ahora (si hay recolector) |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | Bytes de bloques asignados actualmente en uso |
| `gc_check_leaks()` | Informa fugas bajo `-gc boehm_leak`; no hace nada si no |
| `free(ptr)` | Libera un puntero (en `unsafe`) |
| `container.free()` | Libera un array, map o string (en `unsafe`) |

### Condiciones en tiempo de compilación

| Condición | Verdadera cuando |
|---|---|
| `prealloc` | Se compiló con `-prealloc` |
| `autofree` | Se compiló con `-autofree` |
| `ownership ?` | Se compiló con `-ownership` |
| `gcboehm` | Se usa Boehm |
| `vgc ?` | Se usa VGC |

## Ejercicios

1. Ejecuta el ejemplo de uso del heap con el GC por defecto y con `-gc none`, y explica cada booleano.
2. Escribe un struct con un campo string, pásalo por valor a una función dos veces bajo `-ownership`, lee el error, y luego arréglalo con un parámetro `&`.
3. Añade `@[packed]` a un struct que contenga un `u8` y un `int`, y compara `sizeof` con y sin él.

## Siguiente

[Capítulo 19: Herramientas](ch19-tooling.md)
