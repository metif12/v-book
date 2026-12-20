# 编译期条件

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
## 泛型代码中的 `$if`

在泛型函数内部，类型参数 `T` 在编译期已知，所以
`$if T is ...` 让一个函数对每种类型拥有不同的函数体——没有接口，
没有运行时类型检查：

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

## 用 `$d` 读取 `-d` 的值

`-d` 标志可以携带一个值，`$d('name', default)` 在编译期读取它。
类型跟随默认值：

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` 打印 `level = 3`；没有该标志时使用默认值。

