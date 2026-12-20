# 垃圾回收

每次堆分配都需要有人来释放。V 的默认答案是垃圾
回收器：它找到不再被任何东西指向的内存并回收它。大多数
程序保持这个默认值，从不去想它。

## 默认回收器

除非你要求其他模式，V 使用 Boehm-Demers-Weiser 保守式垃圾回收器。
“保守式”意味着它把任何看起来像指针的东西都当作指针：它可能让对象
比必要的多活一会儿，但绝不会释放仍然可达的对象。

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

你从不需要为此调用 `free()`。代价是追踪消耗的一点 CPU，
以及内存可能比你希望的更晚归还。

## 选择模式

| 模式 | 标志 | 谁释放 | 最适合 |
|---|---|---|---|
| Boehm GC（默认） | `-gc boehm` 或不加 | 回收器 | 普通程序、服务器、任何长期运行的东西 |
| 无回收器 | `-gc none` | 你，或退出时的操作系统 | 短命工具、编译器、批处理任务 |
| Arena | `-prealloc` | 退出时一次性全部释放 | 一次性、单线程的批处理工作 |
| 自动释放 | `-autofree` | 编译器插入释放 | 不能运行回收器的程序 |

## -gc none

```bash
v -gc none main.v
```

什么也不回收。内存一直保留到你释放它或进程退出。对于
运行一次就退出的工具——编译器、转换器、脚本——这通常
收益很大：没有追踪、没有停顿，操作系统在退出时回收
一切。

你放弃的是：引用环会泄漏，长期运行的程序会无界增长，
除非用 `unsafe { ptr.free() }` 手动释放（见
[内存管理](ch04-ownership-and-memory.md)）。

## -prealloc

```bash
v -prealloc main.v
```

分配来自大的 arena，进程退出时一切都被释放。它适合
短命、单线程、批处理风格的程序——不适合
服务器。

## -autofree

编译器在值不再被使用时插入释放。它比回收器更严格：
以编译器无法跟踪的方式共享值会被拒绝，而不是泄漏。
[自动释放](ch04-03-autofree.md)对此有详细讲解。

## 0.5.x 中的新特性

V 0.5.2 加入了两个值得了解的内存特性：

- **VGC** - 一个用 V 编写的并发三色标记-清除回收器
  （从 Go 翻译而来），与上面的经典模式并存。
- **`-ownership`** - 一个可选的编译期检查器，拒绝在值被移动后
  继续使用它：

```bash
v -ownership file.v
```

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

## 竞态构建

`-race` 需要默认回收器：`-gc none` 和 `-prealloc` 会让
ThreadSanitizer 看不到分配。想进行竞态测试的程序，
就是要在 GC 下运行的程序。

## 深入

- Boehm 在追踪时会暂停整个世界。对延迟敏感的热循环应当
  尽量少分配，否则停顿会出现在尾部延迟中。
- 内存不会及时归还给操作系统，所以一次尖峰之后进程的 RSS
  可能保持高位。这对回收器来说是正常的。
- `v -stats run main.v` 报告分配情况——在改变模式之前先测量。

## 参考

| 标志 | 效果 |
|---|---|
| （默认）/ `-gc boehm` | Boehm 追踪式回收器 |
| `-gc none` | 无回收器；手动或由操作系统清理 |
| `-prealloc` | Arena 分配，退出时释放 |
| `-autofree` | 编译器插入的释放 |
| `-ownership` | 编译期移动检查（不是回收器） |
| `-race` | 竞态检测器；需要默认回收器 |

## 练习

1. 分别用默认 GC 和 `-gc none` 构建同一个程序，并比较 `v -stats run` 的输出。
2. 解释为什么服务器不应该用 `-prealloc` 构建。
3. 为什么 `-race` 不能与 `-gc none` 一起工作？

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

## 下一步

[自动释放](ch04-03-autofree.md)
