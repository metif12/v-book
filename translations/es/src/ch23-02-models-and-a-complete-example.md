# Models and a Complete Example

Cada campo es una columna, y el nombre del struct es el nombre de la tabla:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- Un campo llamado `id` de tipo entero debe ser el primer campo; `@[primary; serial]` lo convierte en la clave primaria autoincremental.
- `?string` se convierte en una columna que puede ser `NULL`.
- `@[table: 'customers']` encima del struct renombra la tabla (por defecto es el nombre del struct, sensible a mayúsculas).

## Un ejemplo completo

```v
import db.sqlite

struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}

db := sqlite.connect(':memory:')!

sql db {
	create table Customer
}!

bob := Customer{
	name: 'Bob'
	nr_orders: 10
	country: 'uk'
}

sql db {
	insert bob into Customer
}!

println('inserted ${bob.name}')

sql db {
	update Customer set nr_orders = nr_orders + 1 where name == 'Bob'
}!

nr := sql db {
	select count from Customer
}!

println('customers: ${nr}')

uk := sql db {
	select from Customer where country == 'uk' && nr_orders > 0 order by id desc limit 10
}!

println('uk customers: ${uk.len}')

for c in uk {
	println('${c.id}: ${c.name}')
}

partial := sql db {
	select id, name from Customer
}!

println(partial)

sql db {
	delete from Customer where name == 'Bob'
}!

after := sql db {
	select from Customer
}!

println('after delete: ${after.len}')
```
```output
inserted Bob
customers: 1
uk customers: 1
1: Bob
[Customer{
    id: 1
    name: 'Bob'
    nr_orders: 0
    country: Option(none)
}]
after delete: 0
```

Cada bloque `sql db { ... }` es una expresión. Añade `!` para propagar un error de base de datos (o manéjalo con `or { ... }`).
