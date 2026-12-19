# 第 23 章：ORM 与数据库

大多数程序最终都要存储一些东西：一个用户、一个订单、一条笔记。通常的
答案是关系型数据库，而 V 自带一个 ORM（对象关系映射），让你可以用 V 本身
编写查询。

ORM 处于 **alpha 状态**：它能用，但要做好它会变化的准备。

## In this chapter

- [Getting Started](ch23-01-getting-started.md)
- [Models and a Complete Example](ch23-02-models-and-a-complete-example.md)
- [Reading Results and Queries](ch23-03-reading-results-and-queries.md)

## 深入

- ORM 在编译期把你的块翻译成 SQL：结构体上不存在的字段名
  是编译错误，而不是运行时错误。
- 旧的函数调用 API（`orm.new_query`、`QueryBuilder`）已弃用，
  将在 2027-08-17 之后移除；新代码请使用 `sql db { ... }` 语法。
- 参考文档和驱动列表位于 `vlib/orm/` 和 `vlib/db/`。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| `insert Customer{...} into Customer` | 编译错误：ORM 插入需要变量 | 先把结构体赋给变量 |
| 第一个字段不是 `id` | 表没有 ORM 可用的主键 | 以 `id int @[primary; serial]` 开头 |
| 忘记 `!` 或 `or` | 编译错误：查询返回 result | 加上 `!` 或 `or { ... }` |
| 把 `?string` 当作 `string` | 它是 option | 用 `or { '' }` 解包或 match |

## 练习

1. 用标题、作者和年份建模一个 `Book`，插入两本，并查询 2000 年之后的。
2. 添加一个 `?string` 字段，并打印它为 `none` 的行。
3. 更新一行，并用新的查询展示变化。

## 下一步

[第 24 章：形式化验证与 V](ch24-formal-verification.md)
