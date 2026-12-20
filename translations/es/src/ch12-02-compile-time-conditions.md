# Condiciones en tiempo de compilación

`$if` es un `if` que el compilador evalúa y elimina. La rama falsa no se compila en absoluto, así que incluso puede contener código que solo existe en otra plataforma.

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug` es la bandera que activa `v -g`. `custom ?` es una bandera tuya: el `?` significa "¿se pasó `-d custom`?", así que `v -d custom run main.v` cambia esa rama. La misma forma funciona para las banderas integradas - `$if windows`, `$if x64`, `$if prealloc`, `$if ownership` - y la lista completa está en la sección de referencia.
## `$if` en código genérico

Dentro de una función genérica el parámetro de tipo `T` se conoce en tiempo de compilación, así que `$if T is ...` permite que una función tenga un cuerpo distinto por tipo - sin interfaz, sin comprobación de tipo en tiempo de ejecución:

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

## Leer valores de `-d` con `$d`

Una bandera `-d` puede llevar un valor, y `$d('name', default)` lo lee en tiempo de compilación. El tipo sigue al valor por defecto:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` imprime `level = 3`; sin la bandera se usa el valor por defecto.

