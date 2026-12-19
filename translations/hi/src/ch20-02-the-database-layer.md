# The Database Layer

V ORM structs को टेबल्स में बदल देता है। `@[primary; sql: serial]` `id` को
ऑटो-इंक्रीमेंटिंग प्राइमरी की बनाता है:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

एक पूरा प्रोग्राम जो टेबल बनाता, डालता, चुनता, अपडेट और
हटाता है - `:memory:` इसे फ़ाइलसिस्टम से बाहर रखता है:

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

तीन नियम याद रखें:

- `sql db { ... }` एक्सप्रेशन result लौटाता है; `!` एरर फैलाता है,
  `or { ... }` उसे संभालता है।
- `insert` वेरिएबल लेता है, struct लिटरल नहीं। पहले असाइन करें।
- `db.q_int('select ...')` कच्चे SQL का रास्ता है जब ORM काफ़ी न हो। यह भी result लौटाता है।
