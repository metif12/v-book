# 第 11 章：函数式特性

V 不是函数式语言，但它借来了那些让代码更短的特性：
函数是值，可以传给其他函数，并且可以携带它们被书写时所在作用域中的变量。

## 本章内容

- [函数作为值](ch11-01-functions-as-values.md)
- [闭包](ch11-02-closures.md)
- [数组方法与排序](ch11-03-array-methods-and-sorting.md)
- [函数类型](ch11-04-function-types.md)
- [函数与闭包](ch11-05-by-example-functions-and-closures.md)

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 使用外部变量却不列出它 | 编译错误：必须显式列为继承变量 | 写成 `fn [x] () { ... }` |
| 期望捕获能写回 | 外部变量不变 | 返回值，或捕获一个共享容器 |
| 调用 `nums.reduce(...)` | 未知函数 | 使用循环 |
| 比较器接受 `int` 而不是 `&int` | 类型不匹配 | 使用 `fn (a &int, b &int) int` |

## 参考

| 形式 | 含义 |
|---|---|
| `fn (int) int` | 函数类型 |
| `fn (x int) int { ... }` | 匿名函数 |
| `fn [x, mut y] () { ... }` | 带捕获的闭包 |
| `arr.map(fn (x T) U { ... })` | 转换每个元素 |
| `arr.filter(fn (x T) bool { ... })` | 保留匹配的元素 |
| `arr.any(...)` / `arr.all(...)` | 是否有一个 / 是否全部匹配 |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | 自定义排序 |

## 练习

1. 写 `fn apply_all(xs []int, f fn (int) int) []int`，把 `f` 映射到数组上。
2. 构建一个计数器闭包，并解释为什么外部变量不变。
3. 用 `sort_with_compare` 按长度对字符串数组排序。

## 下一步

[第 12 章：高级特性](ch12-advanced-features.md)
