# Compile-time-Schleifen

`$for` rollt seinen Rumpf einmal pro Element einer Quelle aus, die der Compiler kennt. Zwei Alltagsquellen sind die Segmente eines Kompilierzeit-Strings und die Werte eines Enums:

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

Jede Iteration ist generierter Code: `segment` ist ein String-Literal in seinem eigenen Gültigkeitsbereich, und das `$if` wird für jedes einzeln entschieden.
