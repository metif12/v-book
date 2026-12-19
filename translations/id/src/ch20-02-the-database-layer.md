# The Database Layer

ORM V mengubah struct menjadi tabel. `@[primary; sql: serial]` membuat `id` menjadi primary key yang bertambah otomatis:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

Program lengkap yang membuat tabel, menyisipkan, memilih, memperbarui dan menghapus - `:memory:` menjaganya di luar filesystem:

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

Tiga aturan yang perlu dihafal:

- Ekspresi `sql db { ... }` mengembalikan result; `!` meneruskan error, `or { ... }` menanganinya.
- `insert` menerima variabel, bukan literal struct. Assign dulu.
- `db.q_int('select ...')` adalah pintu darurat SQL mentah ketika ORM tidak cukup. Ia juga mengembalikan result.
