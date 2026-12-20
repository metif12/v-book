# Boucles à la compilation

`$for` déroule son corps une fois par élément d'une source que le compilateur connaît. Deux sources du quotidien sont les segments d'une chaîne à la compilation et les valeurs d'un enum :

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

Chaque itération est du code généré : `segment` est un littéral de chaîne dans sa propre portée, et le `$if` est décidé séparément pour chacun.
