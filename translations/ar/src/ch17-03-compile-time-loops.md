# Compile-time Loops

`$for` يفرد جسمه مرة لكل عنصر من مصدر يعرفه المصرِّف. مصدران
يوميان هما مقاطع نص وقت التصريف وقيم enum:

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

كل تكرار كود مولَّد: `segment` نص حرفي في نطاقه الخاص،
و`$if` يُقرَّر لكل واحد على حدة.
