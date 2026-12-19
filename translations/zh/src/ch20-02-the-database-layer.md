# The Database Layer

V 的 ORM 把结构体变成表。`@[primary; sql: serial]` 让 `id` 成为
自增主键：

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

一个完整的程序，涵盖建表、插入、查询、更新和
删除——`:memory:` 让它不落文件系统：

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

fn main() {
	mut db := sqlite.connect(':memory:')!
	sql db {
		create table User
	}!
	alice := User{ name: 'Alice', email: 'alice@example.com' }
	bob := User{ name: 'Bob', email: 'bob@example.com' }
	sql db {
		insert alice into User
	}!
	sql db {
		insert bob into User
	}!

	for u in sql db {
		select from User
	}! {
		println('${u.id} ${u.name} ${u.email}')
	}

	sql db {
		update User set name = 'Alicia' where id == 1
	}!
	one := sql db {
		select from User where id == 1
	}!
	println(one[0].name)

	sql db {
		delete from User where id == 2
	}!
	println(db.q_int('select count(*) from User')!)
}
```
```output
1 Alice alice@example.com
2 Bob bob@example.com
Alicia
1
```

三条要牢记的规则：

- `sql db { ... }` 表达式返回 result；`!` 传播错误，
  `or { ... }` 处理它。
- `insert` 接受变量，而不是结构体字面量。先赋值。
- 当 ORM 不够用时，`db.q_int('select ...')` 触及原始 SQL 逃生口。
  它也返回 result。
