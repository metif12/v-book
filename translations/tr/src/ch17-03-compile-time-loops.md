# Derleme zamanı döngüleri

`$for`, gövdesini derleyicinin bildiği bir kaynağın her öğesi için bir kez açar. Günlük iki kaynak, bir derleme zamanı string'inin parçaları ve bir enum'un değerleridir:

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

Her yineleme üretilmiş koddur: `segment` kendi kapsamında bir string sabitidir ve `$if` her biri için ayrı ayrı kararlaştırılır.
