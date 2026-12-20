# 第 4 章：所有权与内存

每个程序都管理内存：它创建值、使用值，最终
必须让它们离开。各语言的差别在于谁负责最后一步。
V 的答案是默认安全——垃圾回收器——同时提供显式方式，
在需要时接管控制。

本章建立心智模型。五个小节会讲得更深：

- [栈与堆](ch04-01-stack-and-heap.md) - 值住在哪里。
- [垃圾回收](ch04-02-garbage-collection.md) - 释放内存的默认策略。
- [自动释放](ch04-03-autofree.md) - 不用回收器就释放内存。
- [引用](ch04-04-references.md) - 值如何被共享和修改。
- [Memory Internals](ch04-05-memory-internals.md) - layout, attributes and the collector reference.

## 一张图看懂模型

三个问题覆盖了整章：

1. **值住在哪里？** 栈上（快、小、函数返回时释放）或堆上（动态、共享、由某种策略释放）。
2. **谁释放堆内存？** 默认是 Boehm 垃圾回收器。你也可以选择 `-gc none`、`-prealloc` 或 `-autofree`。
3. **谁可以修改变量？** 只有 `mut` 变量或 `mut` 参数——而对于结构体字段，只有声明为 `mut` 的字段。

## 复制与共享

值类型在赋值时复制：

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
    println(a)
    println(b)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 99
    y: 2
}
```

`a` 没有改变：`b` 是独立的副本。

数组的行为不同——变量是一个指向共享缓冲区的
头部：

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a
    b[0] = 99
    println(a)
}
```
```output
[99, 2, 3]
```

两者都打印 `[99, 2, 3]`。当你想要独立数组时，使用 `.clone()`。
[引用](ch04-04-references.md)解释了细节。

## 选择内存策略

| 你的情况 | 使用 |
|---|---|
| 普通程序、服务器 | 默认 GC——什么都不用做 |
| 短命的工具或批处理任务 | `-gc none` |
| 一次性、单线程的批处理工作 | `-prealloc` |
| 无法附带回收器 | `-autofree` |
| 在编译期抓住 use-after-move | `-ownership` |
| 想做竞态测试 | 默认 GC 加 `-race` |

各模式在[垃圾回收](ch04-02-garbage-collection.md)中有比较。

## 0.5.x 中的新特性

V 0.5.2 加入了 VGC（一个并发的标记-清除回收器）以及可选的
`-ownership` 检查器，它会拒绝在值被移动后继续使用该值。两者
都在[垃圾回收](ch04-02-garbage-collection.md)中讲解。

## 小结

现在你知道了 V 内存故事的轮廓：栈与堆的放置、默认的 GC、
可选的手动模式，以及由 `mut` 控制什么可以改变。下一章我们
看结构体——V 中组织数据的主要方式。

## 下一步

[第 5 章：结构体](ch05-structs.md)
