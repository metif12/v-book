# Laços de compilação

`$for` desenrola seu corpo uma vez por item de uma fonte que o compilador conhece. Duas
fontes cotidianas são os segmentos de uma string de tempo de compilação e os valores de um
enum:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

Cada iteração é código gerado: `segment` é um literal de string em seu próprio
escopo, e o `$if` é decidido separadamente para cada um.
