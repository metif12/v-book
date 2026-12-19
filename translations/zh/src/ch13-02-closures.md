# Closures

闭包是使用外部变量的函数。V 要求它们在
`fn` 之后的方括号中列出：

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

捕获的是一个**副本**。`inc` 拥有自己的 `count` 并递增它，这就是
为什么它打印 1 和 2——而 `main` 中的 `count` 仍然是 0。捕获
不会把状态共享回去。

被返回的闭包会让它捕获的副本保持存活：

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```
