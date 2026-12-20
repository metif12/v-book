# Die Datenbank-Schicht

Das V-ORM verwandelt Structs in Tabellen. `@[primary; sql: serial]` macht `id` zu einem automatisch hochzählenden Primärschlüssel:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

Ein vollständiges Programm, das die Tabelle erzeugt, einfügt, auswählt, aktualisiert und löscht - `:memory:` hält es aus dem Dateisystem heraus:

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

Drei Regeln zum Einbrennen:

- Der Ausdruck `sql db { ... }` gibt ein Result zurück; `!` reicht den Fehler weiter, `or { ... }` behandelt ihn.
- `insert` nimmt eine Variable, kein Struct-Literal. Weisen Sie zuerst zu.
- `db.q_int('select ...')` erreicht die rohe SQL-Notausstiegsluke, wenn das ORM nicht reicht. Es gibt ebenfalls ein Result zurück.
