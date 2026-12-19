# Memory Strategies

`-gc none` 完全禁用回收器。内存保持分配，直到你
释放它或进程退出：

```v
fn main() {
    mut data := []int{len: 1000, init: 0}
    for i in 0 .. 1000 {
        data[i] = i * 2
    }
    println(data[500])
    unsafe {
        data.free()
    }
}
```
```output
1000
```

对于短命的工具——编译器、转换器、脚本——这通常是
划算的：没有追踪、没有停顿，操作系统在退出时回收一切。
对于长期运行的程序，除非仔细释放，否则这就是泄漏。

`free()` 作用于指针和内建容器。它属于
`unsafe` 块——在块外调用时编译器会警告：

```bash
v -gc none main.v
```

## 自动释放

`-autofree` 让编译器在值的生命周期结束时插入 `free`
调用，这样更少的对象会到达回收器：

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data
}

fn main() {
    result := build(4)
    println(result)
}

// v -autofree main.v
```
```output
[0, 1, 2, 3]
```

编译器释放它能证明已死的东西，其余的留给 GC，所以
自动释放不是移除回收器的开关——而是一种补充。它
仍被标记为开发中；默认回收器仍是安全的选择。
`-manualfree` 关闭插入的释放，可按构建或用
`@[manualfree]` 按函数。

## Arena 分配：`-prealloc`

`-prealloc` 从大的 arena 分配并成批释放。它面向
短命、单线程、批处理风格的程序——与 `-gc none` 相同的领域，
但无需手动释放：

```v
fn main() {
    $if prealloc {
        println('arena allocation')
    } $else {
        println('default allocation')
    }
}
```
```output
default allocation
```

`v -prealloc run main.v` 打印 `arena allocation`。`$if prealloc`
条件让库代码适应这种模式。

对于程序内部的局部 arena，请导入 `arena` 模块。当一个 arena 被
压入某个线程时，该线程的分配来自它，并一起释放：

```v
import arena

fn main() {
    mut a := arena.new()
    mut results := []string{}
    for i in 0 .. 3 {
        a.push()
        s := 'iteration ${i}: ' + 'x'.repeat(i)
        a.pop()
        results << s.clone()
        a.reset()
    }
    a.free()
    println(results)
}
```
```output
['iteration 0: ', 'iteration 1: x', 'iteration 2: xx']
```

`clone()` 在 `reset()` 复用内存之前把每个结果复制出 arena。
Arena 让用 `-gc none` 构建的长期运行程序中的内存保持有界。
