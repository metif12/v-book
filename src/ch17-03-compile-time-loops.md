# Compile-time Loops

`$for` unrolls its body once per item of a source the compiler knows. Two
everyday sources are the segments of a compile-time string and the values of an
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

Each iteration is generated code: `segment` is a string literal in its own
scope, and the `$if` is decided separately for each one.
