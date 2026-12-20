# Il livello database

L'ORM di V trasforma le struct in tabelle. `@[primary; sql: serial]` rende `id` una
chiave primaria auto-incrementante:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

Un programma completo che crea la tabella, inserisce, seleziona, aggiorna e
cancella - `:memory:` lo tiene fuori dal filesystem:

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

Tre regole da imprimere:

- L'espressione `sql db { ... }` restituisce un risultato; `!` propaga l'errore,
  `or { ... }` lo gestisce.
- `insert` prende una variabile, non un letterale di struct. Assegna prima.
- `db.q_int('select ...')` raggiunge la via di fuga SQL grezza quando l'ORM
  non basta. Restituisce anch'essa un risultato.
