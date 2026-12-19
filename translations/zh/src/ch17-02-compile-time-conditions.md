# Compile-time Conditions

`$if` 是编译器会求值并移除的 `if`。为假的分支根本不会被编译，
所以它甚至可以包含只存在于另一个平台的代码。

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug` 是 `v -g` 设置的标志。`custom ?` 是你自己的标志：`?` 表示
“是否传入了 `-d custom`？”，所以 `v -d custom run main.v` 会翻转该分支。同样的
形式适用于内置标志——`$if windows`、`$if x64`、
`$if prealloc`、`$if ownership`——完整列表在参考部分。
