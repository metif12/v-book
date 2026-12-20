# 第 3 章：基本概念

这里是语言的核心：每个 V 程序都会用到的概念。每一节都是一整页，所以你可以按顺序阅读本章，也可以跳到某个主题。

## 你将学到什么

- [变量与可变性](ch03-01-variables.md) - `:=`、`mut`、遮蔽规则、常量。
- [数据类型](ch03-02-data-types.md) - 整数、浮点数、布尔值、字符串、rune、转换。
- [函数](ch03-03-functions.md) - 参数、返回值、可变参数、函数作为值。
- [注释](ch03-04-comments.md) - 行注释和块注释。
- [控制流](ch03-05-control-flow.md) - `if`、`for`、`match`。
- [变量与类型](ch03-06-by-example-variables-and-types.md)
- [控制流](ch03-07-by-example-flow-of-control.md)

## 先尝一口

本章的一切都出现在一个短程序中：一个函数、一个循环、一个
条件以及字符串插值。

```v
fn classify(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n == 0 {
        return 'zero'
    }
    return 'positive'
}

fn main() {
    for n in [-1, 0, 1] {
        println('${n}: ${classify(n)}')
    }
}
```
```output
-1: negative
0: zero
1: positive
```

## 如何阅读本章

- **初次接触 V：** 按顺序阅读各页。如果某个*深入*部分读起来吃力，就先停下，以后再回来。
- **查阅某个知识点：** 每页末尾都有参考表格和错误表格——直接跳到那里。
- **进阶读者：** *深入*部分涵盖编译器行为、边界情况和性能。

## 小结

读完本章，你就能读写小的 V 程序了。下一章解释它们的内存会发生什么。

## 下一步

[第 4 章：所有权与内存](ch04-ownership-and-memory.md)
