# Compile-time Loops

`$for` 对编译器已知的源中的每一项展开一次函数体。两个
日常来源是编译期字符串的各段和枚举的值：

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

每次迭代都是生成的代码：`segment` 是各自作用域中的字符串字面量，
而 `$if` 对每一个单独决定。
