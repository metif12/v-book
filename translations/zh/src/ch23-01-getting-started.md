# Getting Started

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
