# Modelli e un esempio completo

Ogni campo è una colonna, e il nome della struct è il nome della tabella:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- Un campo chiamato `id` di tipo intero deve essere il primo campo; `@[primary; serial]`
  lo rende la chiave primaria auto-incrementante.
- `?string` diventa una colonna che può essere `NULL`.
- `@[table: 'customers']` sopra la struct rinomina la tabella (il default è
  il nome della struct, case-sensitive).

## Un esempio completo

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

Ogni blocco `sql db { ... }` è un'espressione. Aggiungi `!` per propagare un errore
del database (o gestiscilo con `or { ... }`).
