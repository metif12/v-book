# Compile-time Loops

`$for` membentangkan body-nya sekali per item dari sumber yang diketahui kompiler. Dua sumber sehari-hari adalah segmen string saat kompilasi dan nilai enum:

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

Setiap iterasi adalah kode yang dihasilkan: `segment` adalah literal string di scope-nya sendiri, dan `$if` diputuskan terpisah untuk masing-masing.
