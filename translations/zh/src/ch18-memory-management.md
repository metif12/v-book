# 第 18 章：内存管理深入

程序中的每个值都住在某个地方：函数的栈帧中，或堆上——
在堆上它可以比创建它的栈帧活得更久。之后谁释放堆内存——
垃圾回收器、编译器还是你——就是本章讨论的选择。
V 的默认答案适用于几乎所有程序；本章其余部分讲你需要
另一个答案的情形。

## 基础

### 栈与堆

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

### 默认垃圾回收器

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

### 关闭回收器：`-gc none`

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

### 自动释放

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

### Arena 分配：`-prealloc`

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

## 深入

### VGC：V 自己的回收器

V 还附带自己的回收器，用 V 编写：`-gc vgc`。它是一个并发的
三色标记-清除回收器，带并行标记和大小类
分配，而且因为它就是 V 代码加一个小的平台头文件，它也能在
交叉编译时工作。它需要显式选择：

```v
fn main() {
    $if vgc ? {
        println('using VGC')
    } $else {
        println('using another mode')
    }
}
```
```output
using another mode
```

Boehm 仍是默认；`-gc vgc` 需要主动选择。可用的模式在
参考中列出。

### 所有权检查：`-ownership`

V 有一个可选的所有权系统，受 Rust 启发，在编译期抓住 use-after-move。
它默认关闭，用 `-ownership` 启用。它追踪拥有的值
——用 `.to_owned()` 或 `.clone()` 创建的字符串，以及包含拥有字段的聚合体
——并拒绝在值被移动后继续使用它：

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

给拥有的值赋值会移动它；按值传给函数也会移动它。
`.clone()` 则制造独立副本，而 `&` 借用而不移动：

```v
fn length(s &string) int {
    return s.len
}

fn main() {
    s := 'hello'
    n := length(&s)
    println(n)
    println(s)
}
```
```output
5
hello
```

所有权模式定义了一个 `ownership` 编译期标志，所以代码可以适应：

```v
fn main() {
    $if ownership ? {
        println('ownership checking on')
    } $else {
        println('ownership checking off')
    }
}
```
```output
ownership checking off
```

它是检查器，不是回收器的替代品：程序可以同时用 `-ownership`
和任意 GC 模式构建。在一个已经能工作的程序上运行它，并
修复它报告的问题——或者不用它，这也是大多数程序的做法。

### 结构体布局：`sizeof`、打包与堆放置

`sizeof` 和 `__offsetof` 暴露编译器对类型所做的决定：

```v
struct Mixed {
    a u8
    b int
    c f64
}

fn main() {
    println(sizeof(int))
    println(sizeof(u8))
    println(sizeof(bool))
    println(sizeof(f64))
    println(sizeof(string))
    println(sizeof([]int))
    println(sizeof(Mixed))
    println(__offsetof(Mixed, a))
    println(__offsetof(Mixed, b))
    println(__offsetof(Mixed, c))
}
```
```output
8
1
1
8
24
48
24
0
8
16
```

这些数字是针对 64 位构建的。结构体会被填充，使每个字段从对齐的
偏移开始——这就是为什么 `Mixed` 大于其字段之和。
当大小比速度更重要时，`@[packed]` 去掉填充：

```v
@[packed]
struct Packed {
    a u8
    b int
}

struct Normal {
    a u8
    b int
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Normal))
}
```
```output
9
16
```

`@[heap]` 是另一个方向：它告诉编译器总是把结构体分配到
堆上，当对它的引用必须比创建它的函数活得更久时，这很重要：

```v
@[heap]
struct Node {
mut:
    value int
}

fn make_node(value int) &Node {
    return &Node{value: value}
}

fn main() {
    node := make_node(7)
    println(node.value)
}
```
```output
7
```

### 结构体数组：`@[soa]`

对于按字段扫描的数据——粒子、实体、表中的列——结构体数组会浪费缓存：
每个元素都拖着它的所有字段。`@[soa]` 让 C 后端为一个结构体
生成配套的结构体数组类型：每个字段一个数组，加上 `len` 和 `cap`，以及
`_new`、`_push`、`_get`、`_free` 和相关辅助函数。这个配套类型是 C 层面的
类型，所以需要通过 C 互操作来访问：

```v
@[soa]
struct Particle {
    id   int
    name string
}

@[typedef]
struct C.Particle_SOA {
    len  int
    cap  int
    id   &int
    name &string
}

fn C.Particle_SOA_new(int, int) C.Particle_SOA
fn C.Particle_SOA_push(&C.Particle_SOA, Particle)
fn C.Particle_SOA_get(C.Particle_SOA, int) Particle
fn C.Particle_SOA_free(&C.Particle_SOA)

fn main() {
    mut soa := C.Particle_SOA_new(0, 2)
    for i in 0 .. 5 {
        C.Particle_SOA_push(&soa, Particle{id: i * 10, name: 'p' + i.str()})
    }
    last := C.Particle_SOA_get(soa, 4)
    println('${soa.len}:${soa.cap}:${last.id}:${last.name}')
    C.Particle_SOA_free(&soa)
    println('${soa.len}:${soa.cap}')
}
```
```output
5:8:40:p4
0:0
```

遍历每个 `id` 只触碰 `id` 数组——这就是该布局的意义。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 使用 `byte` | `byte(65)` 是 `unknown function: byte` | 使用 `u8`；`sizeof(u8) == 1` |
| 在长期运行的程序中使用 `-gc none` | 内存无界增长 | 保留回收器，使用 `-autofree`，或手动释放 |
| 在服务器中使用 `-prealloc` | Arena 是成批释放的，而不是按请求 | 使用回收器或 `arena` 局部 arena |
| 在 `-ownership` 下两次传入拥有的字符串 | 编译错误：使用已移动的值 | `.clone()` 它或传 `&s` |
| 在 `free()` 后使用值 | 未定义行为——内存可能被复用 | 只释放你不再使用的东西 |
| 以为 `[]int` 赋值会复制 | 两个名字共享缓冲区 | 调用 `.clone()` |
| 把地址当作稳定的来打印 | 它在运行和构建之间会变化 | 永远不要比较打印出的地址 |

## 参考

### 回收器与内存标志

| 标志 | 效果 |
|---|---|
| （默认）/ `-gc boehm` | Boehm 保守式回收器 |
| `-gc boehm_full`、`-gc boehm_incr` | 完整 / 增量分代回收 |
| `-gc boehm_full_opt`、`-gc boehm_incr_opt` | 两者的优化变体 |
| `-gc boehm_leak` | 用于 `gc_check_leaks()` 的泄漏检测模式 |
| `-gc none` | 无回收器；手动释放或让操作系统清理 |
| `-gc vgc` | V 自己的并发标记-清除回收器 |
| `-autofree` | 在值死亡处插入释放 |
| `-manualfree` | 不插入它们 |
| `-prealloc` | 用于短命批处理程序的 arena 分配 |
| `-ownership` | 编译期移动/借用检查 |
| `-race` | 竞态检测器；不使用 GC 和 `-prealloc` |

### 分配属性

| 属性 | 效果 |
|---|---|
| `@[heap]` | 始终把结构体分配到堆上 |
| `@[packed]` | 移除字段间的填充 |
| `@[soa]` | 生成结构体数组的配套类型 |

### 运行时函数

| 函数 | 含义 |
|---|---|
| `gc_collect()` | 现在运行一次回收（如果有回收器） |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | 当前正在使用的已分配块字节数 |
| `gc_check_leaks()` | 在 `-gc boehm_leak` 下报告泄漏；否则无操作 |
| `free(ptr)` | 释放指针（在 `unsafe` 中） |
| `container.free()` | 释放数组、映射或字符串（在 `unsafe` 中） |

### 编译期条件

| 条件 | 为真的时机 |
|---|---|
| `prealloc` | 用 `-prealloc` 构建 |
| `autofree` | 用 `-autofree` 构建 |
| `ownership ?` | 用 `-ownership` 构建 |
| `gcboehm` | 使用 Boehm |
| `vgc ?` | 使用 VGC |

## 练习

1. 分别用默认 GC 和 `-gc none` 运行堆使用示例，并解释每个布尔值。
2. 写一个带字符串字段的结构体，在 `-ownership` 下按值把它传给函数两次，
   阅读错误，然后用 `&` 参数修复。
3. 给一个包含 `u8` 和 `int` 的结构体加上 `@[packed]`，比较有无它时的 `sizeof`。

## 下一步

[第 19 章：工具链](ch19-tooling.md)
