# Chapter 23: ORM and Databases

Most programs eventually store something: a user, an order, a note. The usual
answer is a relational database, and V ships with an ORM (object-relational
mapping) that lets you write queries in V itself.

The ORM is in an **alpha state**: it works, but expect it to change.

## In this chapter

- [Getting Started](ch23-01-getting-started.md)
- [Models and a Complete Example](ch23-02-models-and-a-complete-example.md)
- [Reading Results and Queries](ch23-03-reading-results-and-queries.md)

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
