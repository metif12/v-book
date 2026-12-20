# Chapter 23: Final Project: Web Application

This chapter builds a small web application end to end: a user directory
served by [Veb](ch20-veb-web-framework.md), backed by SQLite. It is the
project where routing, JSON, forms, a database and error handling meet in
one program - and where the habits from the rest of the book decide how
pleasant the result is.

The app has four routes:

- `GET /` - a welcome page
- `GET /hello/:name` - a path parameter
- `GET /users` - the user list as JSON
- `POST /users` - create a user from a form field

The database is a single file, `app.db`, created on first run.

## In this chapter

- [Project Setup](ch23-01-project-setup.md)
- [The Database Layer](ch23-02-the-database-layer.md)
- [The Web Layer](ch23-03-the-web-layer.md)
- [Putting Them Together](ch23-04-putting-them-together.md)

## Going deeper

**JSON is the struct.** `ctx.json(users)` serializes the `[]User` slice with
the field names as keys, so a struct shaped for the API is the API
documentation.

**Query strings are a map.** `ctx.query` holds the URL parameters -
`/search?q=v` gives `ctx.query['q'] == 'v'` - while `ctx.form` holds the
request body. Do not reach for `form` on a GET.

**Errors are responses.** `ctx.request_error(msg)` sends a 400,
`ctx.server_error(msg)` a 500, and both return `veb.Result` so a handler can
`return` them. A handler that returns `ctx.text` answers 200 by default.

**One connection, many requests.** `App` is shared by every request, and
`sqlite.DB` is a handle. Open it once in `main` instead of per request, and
keep writes short - SQLite allows one writer at a time.

**Raw SQL is a sharp tool.** The ORM parameterizes values. String-building a
query with user input - `db.exec("select * from User where name = '${name}'")`
- is how SQL injection happens; keep user data out of the SQL text.

**Serving HTML and files.** `ctx.html('<h1>Users</h1>')` sends HTML directly.
For real pages, Veb supports V templates with `$tmpl`, covered in Chapter 20.
A directory of CSS and images can be mounted with
`app.mount_static_folder_at(dir, '/assets')`.

**Deploying it.** A V web server is a single binary. Build it with `-prod`,
put `app.db` on a persistent volume, and read
[Chapter 18](ch18-cross-compilation-and-deployment.md) for containers and
cross builds.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | Compile error: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | Compile error: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` then `insert u into User` |
| Ignoring a `sqlite` result | Compile error: the call returns a result and must be handled | Add `!` or `or { ... }` |
| Forgetting `create table` | V panic: `no such table: user` | Create the schema at startup |
| Reading `ctx.form` on a GET | No form data is set | Use `ctx.query` for the URL |
| Opening a DB per request | A connection per request, with no shared state | One `sqlite.DB` in `App` |
| Building SQL with user input | SQL injection | Use the ORM, or parameters |

## Reference

| Piece | Form |
|---|---|
| Route | `@['/path']` above a method |
| Route with method | `@['/path'; post]` |
| Path parameter | `@['/users/:id']`, handler argument `id string` |
| App | `veb.run[App, Context](mut app, port)` |
| Text / HTML / JSON | `ctx.text(s)`, `ctx.html(s)`, `ctx.json(v)` |
| Errors | `ctx.request_error(msg)`, `ctx.server_error(msg)` |
| Redirect | `ctx.redirect(url, typ: .see_other)` |
| Form / query | `ctx.form['name']`, `ctx.query['q']` |
| Table | `struct User { id int @[primary; sql: serial] ... }` |
| SQL block | `sql db { select from User where id == 1 }!` |
| Raw SQL | `db.exec(sql)!`, `db.q_int(sql)!` |

## Exercises

1. Add `GET /users/:id` that returns one user as JSON, and 404 when the id
   does not exist.
2. Add an `email` form field to the create route, and reject an address with
   no `@` using `ctx.request_error`.
3. Render the user list as an HTML table with `ctx.html`, and link the JSON
   endpoint from the page.

You have now built a real full-stack V program: a typed database layer, a
web server, and an API. The next two chapters take it the rest of the way -
building binaries for other machines, and making them fast.
