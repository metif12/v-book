# Reading Results and Queries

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
