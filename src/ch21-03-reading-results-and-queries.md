# Reading Results and Queries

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
