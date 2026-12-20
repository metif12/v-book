# La capa de base de datos

El ORM de V convierte structs en tablas. `@[primary; sql: serial]` hace que `id` sea una clave primaria autoincremental:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

Un programa completo que crea la tabla, inserta, selecciona, actualiza y elimina - `:memory:` lo mantiene fuera del sistema de archivos:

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

Tres reglas para grabar a fuego:

- La expresión `sql db { ... }` devuelve un resultado; `!` propaga el error, `or { ... }` lo maneja.
- `insert` recibe una variable, no un literal de struct. Asigna primero.
- `db.q_int('select ...')` llega a la escapatoria de SQL crudo cuando el ORM no basta. También devuelve un resultado.
