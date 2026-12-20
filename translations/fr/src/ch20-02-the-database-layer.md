# La couche base de données

L'ORM de V transforme les structs en tables. `@[primary; sql: serial]` fait de `id` une clé primaire auto-incrémentée :

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

Un programme complet qui crée la table, insère, sélectionne, met à jour et supprime - `:memory:` le garde hors du système de fichiers :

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

Trois règles à graver :
- L'expression `sql db { ... }` renvoie un résultat ; `!` propage l'erreur, `or { ... }` la gère.
- `insert` prend une variable, pas un littéral de struct. Affectez d'abord.
- `db.q_int('select ...')` atteint la trappe SQL brute quand l'ORM ne suffit pas. Elle renvoie aussi un résultat.
