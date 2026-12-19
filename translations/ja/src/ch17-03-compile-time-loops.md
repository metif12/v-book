# Compile-time Loops

`$for`はコンパイラが知っている源の項目ごとに本体を展開します。日常的な源はコンパイル時の文字列のセグメントと、enumの値です：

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

各反復は生成コードです：`segment`はそれぞれのスコープの文字列リテラルで、`$if`はそれぞれについて別々に判定されます。
