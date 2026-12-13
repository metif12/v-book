# Chapter 23: ORM and Databases

Most programs eventually store something: a user, an order, a note. The usual
answer is a relational database, and V ships with an ORM (object-relational
mapping) that lets you write queries in V itself.

The ORM is in an **alpha state**: it works, but expect it to change.

## What the ORM gives you

- One syntax for several SQL databases - SQLite, MySQL and Postgres today.
- Queries written in V, checked by the compiler.
- Parameterised queries, so user input cannot inject SQL.
- Results as typed structs - no manual row parsing.

## Connecting

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` is perfect for examples and tests: the database disappears when the
program ends. A real application uses a file.

## A struct is a table

Each field is a column, and the struct name is the table name:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- A field named `id` of an integer type must be the first field; `@[primary; serial]`
  makes it the auto-incrementing primary key.
- `?string` becomes a column that can be `NULL`.
- `@[table: 'customers']` above the struct renames the table (the default is
  the struct name, case-sensitive).

## A complete example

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

Every `sql db { ... }` block is an expression. Add `!` to propagate a database
error (or handle it with `or { ... }`).

## Reading the results

- `select from Customer` returns `[]Customer` - a typed array you can loop.
- `select count from Customer` returns an `int`.
- `select id, name from Customer` still returns `[]Customer`; the fields you did
  not select keep their zero values.
- An optional field prints wrapped in `Option(...)` - `Option('uk')` for a set value.

## Query reference

| Statement | Example |
|---|---|
| Create a table | `create table Customer` |
| Insert a row | `insert customer into Customer` |
| Update | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| Delete | `delete from Customer where name == 'Bob'` |
| Select all | `select from Customer` |
| Filter and sort | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| Count | `select count from Customer` |
| Some columns | `select id, name from Customer` |

Conditions use V operators: `==`, `!=`, `<`, `>`, `&&`, `||`.

## Going deeper

- The ORM translates your block to SQL at compile time: a field name that does
  not exist on the struct is a compile error, not a runtime one.
- The old function-call API (`orm.new_query`, `QueryBuilder`) is deprecated and
  will be removed after 2027-08-17; use the `sql db { ... }` syntax for new code.
- The reference and the driver list live in `vlib/orm/` and `vlib/db/`.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `insert Customer{...} into Customer` | Compile error: ORM insert requires a variable | Assign the struct to a variable first |
| No `id` field first | The table has no primary key the ORM can use | Start with `id int @[primary; serial]` |
| Forgetting `!` or `or` | Compile error: the query returns a result | Add `!` or `or { ... }` |
| Treating a `?string` as `string` | It is an option | Unwrap it with `or { '' }` or match |

## Exercises

1. Model a `Book` with title, author and year, insert two of them and select the ones after 2000.
2. Add a `?string` field and print the rows where it is `none`.
3. Update a row and show the change with a new select.

## Next

[Chapter 24: Formal Verification and V](ch24-formal-verification.md)
