# 第 24 章：形式化验证与 V

## In this chapter

- [The Idea](ch24-01-the-idea.md)
- [Types and Exhaustiveness](ch24-02-types-and-exhaustiveness.md)
- [Guards and Invariants](ch24-03-guards-and-invariants.md)
- [Designing for Verification](ch24-04-designing-for-verification.md)

## 参考

| 你想要 | V 提供 |
|---|---|
| 对枚举所有值成立的性质 | 穷尽的 `match` |
| 没有 null 崩溃 | `?T` |
| 被处理的错误 | `!T` |
| 编译期前置条件 | `$if` + `$compile_error` |
| 运行时的不变量 | `assert` |
| 静态检查的移动 | `-ownership` |
| 测试时发现的竞态 | `-race` |

## 练习

1. 对三个形状的枚举写一个 `match`，再添加第四个变体——阅读编译器错误。
2. 写一个泛型函数，其 `$else` 分支调用 `$compile_error`，并尝试用 `bool` 实例化它。
3. 给一个计算最大值的函数添加 `assert`，并解释什么输入会破坏它。

## 下一步

[附录 A：关键字](appendix-a-keywords.md)
