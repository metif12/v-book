# 第 18 章：内存管理深入

程序中的每个值都住在某个地方：函数的栈帧中，或堆上——
在堆上它可以比创建它的栈帧活得更久。之后谁释放堆内存——
垃圾回收器、编译器还是你——就是本章讨论的选择。
V 的默认答案适用于几乎所有程序；本章其余部分讲你需要
另一个答案的情形。


## In this chapter

- [Stack, Heap and the Collector](ch18-01-stack-heap-and-the-collector.md)
- [Memory Strategies](ch18-02-memory-strategies.md)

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
