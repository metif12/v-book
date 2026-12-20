# طبقة قاعدة البيانات

ORM الخاص بـ V يحوّل الـ structs إلى جداول. `@[primary; sql: serial]` يجعل `id`
مفتاحاً أساسياً يتزايد تلقائياً:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

برنامج كامل ينشئ الجدول ويدرج ويختار ويحدّث ويحذف - و`:memory:` يبقيه خارج نظام الملفات:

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

ثلاث قواعد يجب أن تحفظها:
- تعبير `sql db { ... }` يعيد نتيجة؛ `!` يمرر الخطأ،
  و`or { ... }` يعالجه.
- `insert` يأخذ متغيراً، لا حرفي struct. أسند أولاً.
- `db.q_int('select ...')` يصل إلى مخرج SQL الخام عندما لا يكفي الـ ORM.
  يعيد نتيجة أيضاً.
