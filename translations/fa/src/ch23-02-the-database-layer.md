# لایهٔ دیتابیس

ORMی V struct ها را به جدول تبدیل می‌کند. `@[primary; sql: serial]` فیلد `id` را به کلید اصلی خودافزا تبدیل می‌کند:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

یک برنامه کامل که جدول می‌سازد، درج، انتخاب، به‌روزرسانی و حذف می‌کند - `:memory:` آن را از فایل‌سیستم بیرون نگه می‌دارد:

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

سه قاعده که باید در ذهن حک شوند:

- عبارت `sql db { ... }` یک result برمی‌گرداند؛ `!` خطا را منتشر می‌کند و `or { ... }` مدیریتش می‌کند.
- `insert` یک متغیر می‌گیرد، نه struct literal. اول تخصیص دهید.
- `db.q_int('select ...')` وقتی ORM کافی نیست به دریچه فرار SQL خام می‌رسد. آن هم result برمی‌گرداند.
