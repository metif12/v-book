# The Database Layer

V ORM struct-কে টেবিলে বদলায়। `@[primary; sql: serial]` `id`-কে স্বয়ংক্রিয়ভাবে বাড়া primary key বানায়:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

সম্পূর্ণ প্রোগ্রাম যা টেবিল তৈরি, insert, select, update আর delete করে - `:memory:` এটিকে ফাইলসিস্টেমের বাইরে রাখে:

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

মনে গেঁথে নেওয়ার তিনটি নিয়ম:

- `sql db { ... }` এক্সপ্রেশন একটি result দেয়; `!` এরর প্রোপাগেট করে,
  `or { ... }` তা সামলায়।
- `insert` ভেরিয়েবল নেয়, struct লিটারাল নয়। আগে অ্যাসাইন করুন।
- ORM যথেষ্ট না হলে `db.q_int('select ...')` কাঁচা SQL-এর এস্কেপ হ্যাচে পৌঁছায়। এটিও result দেয়।
