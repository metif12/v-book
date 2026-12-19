# The Database Layer

V ORM'u struct'ları tablolara dönüştürür. `@[primary; sql: serial]`, `id`'yi otomatik artan bir birincil anahtar yapar:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

Tabloyu oluşturan, ekleyen, seçen, güncelleyen ve silen tam bir program - `:memory:` onu dosya sisteminin dışında tutar:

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

Kafaya kazınacak üç kural:

- `sql db { ... }` ifadesi bir result döndürür; `!` hatayı yayar, `or { ... }`
  onu ele alır.
- `insert` bir struct sabiti değil bir değişken alır. Önce atayın.
- `db.q_int('select ...')` ORM yeterli olmadığında ham SQL kaçış kapısına ulaşır.
  O da bir result döndürür.
