# Compile-time Conditions

`$if` é um `if` que o compilador avalia e remove. O ramo que é
falso não é compilado de jeito nenhum, então ele pode até conter código que só existe em
outra plataforma.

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

`debug` é a flag que `v -g` define. `custom ?` é uma flag sua: o `?` significa
"`-d custom` foi passada?", então `v -d custom run main.v` vira aquele ramo. A
mesma forma funciona para as flags embutidas - `$if windows`, `$if x64`,
`$if prealloc`, `$if ownership` - e a lista completa está na seção de referência.
