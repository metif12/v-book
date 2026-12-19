# The Database Layer

ORM в V превращает структуры в таблицы. `@[primary; sql: serial]` делает `id`
автоинкрементным первичным ключом:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

Полная программа, которая создаёт таблицу, вставляет, выбирает, обновляет и
удаляет - `:memory:` держит её вне файловой системы:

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

Три правила, которые стоит затвердить:

- Выражение `sql db { ... }` возвращает result; `!` распространяет ошибку,
  `or { ... }` её обрабатывает.
- `insert` принимает переменную, а не литерал структуры. Сначала присвойте.
- `db.q_int('select ...')` - лазейка к сырому SQL, когда ORM
  недостаточно. Она тоже возвращает result.
