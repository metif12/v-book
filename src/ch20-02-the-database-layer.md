# The Database Layer

The V ORM turns structs into tables. `@[primary; sql: serial]` makes `id` an
auto-incrementing primary key:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

A complete program that creates the table, inserts, selects, updates and
deletes - `:memory:` keeps it out of the filesystem:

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

Three rules to burn in:

- The `sql db { ... }` expression returns a result; `!` propagates the error,
  `or { ... }` handles it.
- `insert` takes a variable, not a struct literal. Assign first.
- `db.q_int('select ...')` reaches the raw SQL escape hatch when the ORM is
  not enough. It also returns a result.
