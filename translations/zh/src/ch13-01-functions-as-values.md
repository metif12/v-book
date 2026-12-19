# Functions as Values

函数类型按它的签名书写——`fn (int) int` 表示“一个接受 `int`
并返回 `int` 的函数”：

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## 匿名函数

函数字面量没有名字：

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```
