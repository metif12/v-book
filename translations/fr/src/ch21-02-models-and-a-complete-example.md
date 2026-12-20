# Modèles et un exemple complet

Chaque champ est une colonne, et le nom de la struct est le nom de la table :

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- Un champ nommé `id` d'un type entier doit être le premier champ ; `@[primary; serial]` en fait la clé primaire auto-incrémentée.
- `?string` devient une colonne qui peut être `NULL`.
- `@[table: 'customers']` au-dessus de la struct renomme la table (le défaut est le nom de la struct, sensible à la casse).

## Un exemple complet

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

Chaque bloc `sql db { ... }` est une expression. Ajoutez `!` pour propager une erreur de base de données (ou gérez-la avec `or { ... }`).
