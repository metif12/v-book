# 第 23 章：ORM 与数据库

大多数程序最终都要存储一些东西：一个用户、一个订单、一条笔记。通常的
答案是关系型数据库，而 V 自带一个 ORM（对象关系映射），让你可以用 V 本身
编写查询。

ORM 处于 **alpha 状态**：它能用，但要做好它会变化的准备。

## ORM 给你什么

- 一套语法支持多种 SQL 数据库——目前是 SQLite、MySQL 和 Postgres。
- 用 V 编写、由编译器检查的查询。
- 参数化查询，所以用户输入无法注入 SQL。
- 结果就是带类型的结构体——无需手工解析行。

## 连接

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` 非常适合示例和测试：程序结束时数据库就消失了。
真实应用使用文件。

## 结构体就是表

每个字段是一列，结构体名就是表名：

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- 名为 `id` 的整数字段必须是第一个字段；`@[primary; serial]`
  使它成为自增主键。
- `?string` 变成可以为 `NULL` 的列。
- 结构体上方的 `@[table: 'customers']` 重命名表（默认是
  结构体名，区分大小写）。

## 一个完整的例子

```v
import db.sqlite

struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}

db := sqlite.connect(':memory:')!

sql db {
	create table Customer
}!

bob := Customer{
	name: 'Bob'
	nr_orders: 10
	country: 'uk'
}

sql db {
	insert bob into Customer
}!

println('inserted ${bob.name}')

sql db {
	update Customer set nr_orders = nr_orders + 1 where name == 'Bob'
}!

nr := sql db {
	select count from Customer
}!

println('customers: ${nr}')

uk := sql db {
	select from Customer where country == 'uk' && nr_orders > 0 order by id desc limit 10
}!

println('uk customers: ${uk.len}')

for c in uk {
	println('${c.id}: ${c.name}')
}

partial := sql db {
	select id, name from Customer
}!

println(partial)

sql db {
	delete from Customer where name == 'Bob'
}!

after := sql db {
	select from Customer
}!

println('after delete: ${after.len}')
```
```output
inserted Bob
customers: 1
uk customers: 1
1: Bob
[Customer{
    id: 1
    name: 'Bob'
    nr_orders: 0
    country: Option(none)
}]
after delete: 0
```

每个 `sql db { ... }` 块都是表达式。加上 `!` 传播数据库
错误（或用 `or { ... }` 处理它）。

## 读取结果

- `select from Customer` 返回 `[]Customer`——一个可以循环的带类型数组。
- `select count from Customer` 返回 `int`。
- `select id, name from Customer` 仍返回 `[]Customer`；未选择的字段
  保持零值。
- 可选字段打印时会包在 `Option(...)` 中——已设置的值是 `Option('uk')`。

## 查询参考

| 语句 | 示例 |
|---|---|
| 创建表 | `create table Customer` |
| 插入一行 | `insert customer into Customer` |
| 更新 | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| 删除 | `delete from Customer where name == 'Bob'` |
| 查询全部 | `select from Customer` |
| 过滤与排序 | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| 计数 | `select count from Customer` |
| 部分列 | `select id, name from Customer` |

条件使用 V 运算符：`==`、`!=`、`<`、`>`、`&&`、`||`。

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
