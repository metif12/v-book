# Stack, Heap and the Collector

局部标量和小型结构体住在栈上。它们很便宜：分配
一个就是移动栈指针，而释放一个在函数返回时自动
发生。

堆内存不同。它按需分配，通过指针共享，
并单独释放。字符串、数组和映射由堆支撑，而地址逃逸出
函数的结构体会被编译器提升到堆上。

这就是为什么两组类型的复制行为不同：

```v
struct Point {
mut:
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    mut b := a
    b.x = 99
    println('a.x = ${a.x}, b.x = ${b.x}')

    mut xs := [1, 2, 3]
    mut ys := xs
    ys[0] = 99
    println(xs)
    println(ys)
}
```
```output
a.x = 1, b.x = 99
[99, 2, 3]
[99, 2, 3]
```

结构体是值：`b := a` 复制它，所以 `a` 不受影响。数组变量
是指向共享缓冲区的小头部：`ys := xs` 复制头部，所以
两个名字看到相同的元素。想要独立数组时使用 `.clone()`。

## 默认垃圾回收器

默认情况下 V 附带垃圾回收器：不再被任何东西指向的堆内存
会被回收。你正常分配，从不需要调用 `free`：

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

默认回收器是 Boehm-Demers-Weiser 回收器（`-gc boehm`）。它
追踪程序仍能到达的东西并回收其余部分：没有任何东西指向的内存
被释放，仍然可达的内存被保留，即使
它比严格需要的多保留了一会儿。

你可以问回收器它在做什么。`gc_heap_usage()` 返回一个
`GCHeapUsage` 结构体，`gc_memory_use()` 返回正在使用的字节数：

```v
fn main() {
    mut data := []int{len: 1000, init: 1}
    data << 2
    usage := gc_heap_usage()
    println(usage.heap_size > 0)
    println(usage.total_bytes > 0)
    println(gc_memory_use() > 0)
    gc_collect()
    println(data.len)
}
```
```output
true
true
true
1001
```

同一个程序用 `-gc none` 编译会打印三次 `false`：没有
回收器，就没有什么可报告的。
