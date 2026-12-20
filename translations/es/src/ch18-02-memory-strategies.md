# Estrategias de memoria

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

## Autofree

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
