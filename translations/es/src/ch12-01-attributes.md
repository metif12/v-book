# Atributos

Un atributo es una instrucción al compilador escrita en `@[...]` justo antes de una declaración. Se aplica solo a esa declaración, y varios se pueden combinar con `;`.

`@[deprecated]` marca un elemento como viejo. El compilador advierte dondequiera que se siga usando, y un argumento añade el motivo:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

Las advertencias son mensajes en tiempo de compilación en stderr - el programa igual se ejecuta.

`@[inline]` pide al compilador de C que pegue una función pequeña en sus puntos de llamada, eliminando la sobrecarga de la llamada a costa de un binario más grande:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` marca una función como una que hace cosas peligrosas. Se advierte a los llamadores a menos que la llamen dentro de un bloque `unsafe`:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```
## Atributos que dependen de la compilación

`@[if condition]` compila una declaración solo cuando la condición se cumple, que es como un helper solo-de-debug existe en compilaciones debug y desaparece en compilaciones release:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

Solo las funciones que no devuelven nada pueden llevar `@[if]`, porque un llamador no puede usar un valor que puede no existir.

