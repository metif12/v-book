# Cicli in fase di compilazione

`$for` svolge il suo corpo una volta per ogni elemento di una fonte che il compilatore conosce. Due
fonti quotidiane sono i segmenti di una stringa a tempo di compilazione e i valori di un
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

Ogni iterazione è codice generato: `segment` è un letterale stringa nel proprio
scope, e il `$if` è deciso separatamente per ognuno.
