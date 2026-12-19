# The Database Layer

V کا ORM structs کو جدولوں میں بدلتا ہے۔ `@[primary; sql: serial]` `id` کو
خود بڑھنے والی پرائمری کلید بناتا ہے:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

مکمل پروگرام جو جدول بناتا، داخل کرتا، منتخب کرتا، اپ ڈیٹ کرتا اور حذف کرتا ہے - `:memory:` اسے فائل سسٹم سے باہر رکھتا ہے:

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

تین قواعد یاد رکھیں:

- `sql db { ... }` اظہار رزلٹ واپس کرتا ہے؛ `!` خرابی آگے بھیجتا ہے،
  `or { ... }` اسے سنبھالتا ہے۔
- `insert` متغیر لیتا ہے، struct لٹرل نہیں۔ پہلے اسمائن کریں۔
- جب ORM کافی نہ ہو تو `db.q_int('select ...')` خام SQL تک پہنچنے کا راستہ ہے۔
  یہ بھی رزلٹ واپس کرتا ہے۔
