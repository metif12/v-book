# Bucles en tiempo de compilación

`$for` desenrolla su cuerpo una vez por elemento de una fuente que el compilador conoce. Dos fuentes cotidianas son los segmentos de un string en tiempo de compilación y los valores de un enum:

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

Cada iteración es código generado: `segment` es un literal de string en su propio ámbito, y el `$if` se decide por separado para cada uno.
