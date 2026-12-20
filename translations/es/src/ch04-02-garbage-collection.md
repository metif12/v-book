# Recolección de Basura

Toda asignación en el heap necesita a alguien que la libere. La respuesta por defecto de V es un recolector de basura: encuentra la memoria que ya nada apunta y la reclama. La mayoría de los programas mantiene ese valor por defecto y nunca piensa en ello.

## El recolector por defecto

V usa el recolector de basura conservador Boehm-Demers-Weiser a menos que pidas otro modo. "Conservador" significa que trata como puntero cualquier cosa que lo parezca: puede mantener un objeto vivo un poco más de lo necesario, pero nunca libera uno que siga siendo alcanzable.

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

Nunca llamas a `free()` por esto. El intercambio es un poco de CPU para el rastreo, y memoria que puede devolverse más tarde de lo que te gustaría.

## Elegir un modo

| Modo | Bandera | Quién libera | Mejor para |
|---|---|---|---|
| GC de Boehm (por defecto) | `-gc boehm` o nada | El recolector | Programas ordinarios, servidores, cualquier cosa de larga vida |
| Sin recolector | `-gc none` | Tú, o el SO al salir | Herramientas de corta vida, compiladores, jobs por lotes |
| Arena | `-prealloc` | Todo a la vez, al salir | Trabajo por lotes de una sola vez, monohilo |
| Autofree | `-autofree` | El compilador inserta liberaciones | Programas que no deben ejecutar un recolector |

## -gc none

```bash
v -gc none main.v
```

No se recoge nada. La memoria permanece hasta que la liberes o el proceso salga. Para una herramienta que se ejecuta una vez y sale - un compilador, un conversor, un script - eso suele ser una gran ganancia: sin rastreo, sin pausas, y el sistema operativo reclama todo al salir.

Lo que cedes a cambio: un ciclo de referencias se filtra, y un programa de larga vida crece sin límite a menos que libere a mano con `unsafe { ptr.free() }` (consulta [Gestión de Memoria](ch04-ownership-and-memory.md)).

## -prealloc

```bash
v -prealloc main.v
```

Las asignaciones vienen de arenas grandes, y todo se libera cuando el proceso sale. Le sienta bien a programas de corta vida, monohilo, estilo lote - no a servidores.

## -autofree

El compilador inserta liberaciones donde un valor deja de usarse. Es más estricto que el recolector: compartir un valor de una forma que el compilador no puede seguir se rechaza en lugar de filtrarse. [Autofree](ch04-03-autofree.md) lo cubre.

## Nuevo en 0.5.x

V 0.5.2 añadió dos características de memoria que vale la pena conocer:

- **VGC** - un recolector mark-and-sweep tricolor concurrente escrito en V (traducido de Go), junto a los modos clásicos de arriba.
- **`-ownership`** - un comprobador opcional en tiempo de compilación que rechaza usar un valor después de haber sido movido:

```bash
v -ownership file.v
```

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

## Compilaciones con -race

`-race` necesita el recolector por defecto: `-gc none` y `-prealloc` ocultan asignaciones a ThreadSanitizer. Un programa que quieres probar con -race es un programa que ejecutas bajo el GC.

## Profundizando

- Boehm detiene el mundo mientras rastrea. Un bucle caliente sensible a latencia debería asignar poco, o las pausas aparecerán en la cola.
- La memoria no se devuelve al sistema operativo de inmediato, así que el RSS de un proceso puede seguir alto después de un pico. Eso es normal en los recolectores.
- `v -stats run main.v` informa de las asignaciones - mide antes de cambiar de modo.

## Referencia

| Bandera | Efecto |
|---|---|
| (por defecto) / `-gc boehm` | Recolector de rastreo Boehm |
| `-gc none` | Sin recolector; limpieza manual o del SO |
| `-prealloc` | Asignación por arena, liberada al salir |
| `-autofree` | Liberaciones insertadas por el compilador |
| `-ownership` | Comprobación de movimientos en tiempo de compilación (no es un recolector) |
| `-race` | Detector de carreras; requiere el recolector por defecto |

## Ejercicios

1. Compila el mismo programa con el GC por defecto y con `-gc none`, y compara la salida de `v -stats run`.
2. Explica por qué un servidor no debería compilarse con `-prealloc`.
3. ¿Por qué `-race` se niega a funcionar con `-gc none`?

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

## Asignación en arena: `-prealloc`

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

## Siguiente

[Autofree](ch04-03-autofree.md)
