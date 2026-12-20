# Циклы времени компиляции

`$for` разворачивает своё тело по одному разу на элемент источника, известного компилятору. Два
повседневных источника - сегменты строки времени компиляции и значения
перечисления:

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

Каждая итерация - это сгенерированный код: `segment` является строковым литералом в своей
области видимости, и `$if` решается для каждого отдельно.
