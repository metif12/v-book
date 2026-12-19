# The Database Layer

VのORMはstructをテーブルに変えます。`@[primary; sql: serial]`は`id`を自動インクリメントの主キーにします：

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

テーブルを作り、挿入し、選択し、更新し、削除する完全なプログラムです - `:memory:`はそれをファイルシステムの外に保ちます：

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

焼き付けておくべき3つのルール：

- `sql db { ... }`の式はresultを返します。`!`はエラーを伝播し、`or { ... }`はそれを扱います。
- `insert`はstructリテラルではなく変数を取ります。先に代入してください。
- `db.q_int('select ...')`はORMで足りないときの生SQLの抜け道です。これもresultを返します。
