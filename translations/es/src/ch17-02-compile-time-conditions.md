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
