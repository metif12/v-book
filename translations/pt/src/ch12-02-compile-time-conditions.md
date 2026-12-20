# Condições de compilação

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
## `$if` em código genérico

Dentro de uma função genérica o parâmetro de tipo `T` é conhecido em tempo de compilação, então
`$if T is ...` deixa uma função ter um corpo diferente por tipo - sem interface,
sem verificação de tipo em tempo de execução:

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

## Lendo valores `-d` com `$d`

Uma flag `-d` pode carregar um valor, e `$d('name', default)` o lê em tempo de
compilação. O tipo segue o padrão:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` imprime `level = 3`; sem a flag o padrão é
usado.

