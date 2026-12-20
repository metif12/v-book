# 属性

属性是用 `@[...]` 写在声明正前方的编译器指令。它只
作用于该声明，多个属性可以用 `;` 组合。

`@[deprecated]` 把条目标记为旧。编译器在它仍被使用的地方发出警告，
参数则补充原因：

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

警告是 stderr 上的编译期消息——程序仍会运行。

`@[inline]` 请求 C 编译器把小函数粘贴到调用处，
消除调用开销，代价是更大的二进制文件：

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` 把函数标记为做危险事情。除非在 `unsafe` 块中调用，
否则调用者会收到警告：

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```
## 依赖构建的属性

`@[if condition]` 只在条件成立时编译声明，这就是只在调试构建中
存在、在发布构建中消失的辅助函数的工作方式：

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

只有不返回任何值的函数才能带 `@[if]`，因为调用者无法
使用一个可能不存在的值。

