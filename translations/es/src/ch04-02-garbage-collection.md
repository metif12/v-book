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

Lo que cedes a cambio: un ciclo de referencias se filtra, y un programa de larga vida crece sin límite a menos que libere a mano con `unsafe { ptr.free() }` (consulta [Gestión de Memoria](ch18-memory-management.md)).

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

## Siguiente

[Autofree](ch04-03-autofree.md)
