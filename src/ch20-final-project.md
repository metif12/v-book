# Chapter 20: Final Project: Web Application

This chapter builds a small web application end to end: a user directory
served by [Veb](ch15-veb-web-framework.md), backed by SQLite. It is the
project where routing, JSON, forms, a database and error handling meet in
one program - and where the habits from the rest of the book decide how
pleasant the result is.

The app has four routes:

- `GET /` - a welcome page
- `GET /hello/:name` - a path parameter
- `GET /users` - the user list as JSON
- `POST /users` - create a user from a form field

The database is a single file, `app.db`, created on first run.

## Project setup

```bash
mkdir myapp
cd myapp
v init
```

Both `veb` and `db.sqlite` ship with V, so there is nothing to install. Keep
the generated `v.mod` and replace `main.v`.

## The database layer

The V ORM turns structs into tables. `@[primary; sql: serial]` makes `id` an
auto-incrementing primary key:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

A complete program that creates the table, inserts, selects, updates and
deletes - `:memory:` keeps it out of the filesystem:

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

Three rules to burn in:

- The `sql db { ... }` expression returns a result; `!` propagates the error,
  `or { ... }` handles it.
- `insert` takes a variable, not a struct literal. Assign first.
- `db.q_int('select ...')` reaches the raw SQL escape hatch when the ORM is
  not enough. It also returns a result.

## The web layer

Veb is covered in [Chapter 15](ch15-veb-web-framework.md); the short version
is a `Context` struct embedding `veb.Context`, an `App` struct holding shared
state, and methods annotated with route attributes:

```v no_run
import veb

struct Context {
	veb.Context
}

struct App {}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`veb.run` starts the server and never returns, which is why these blocks are
marked `v no_run`: `v -check` still compiles them, but running one would
block forever.

The context argument must be `mut` - the response methods write through it -
and the handler returns `veb.Result`, which is what `ctx.text`, `ctx.json`
and friends produce.

## Putting them together

The `App` owns the database handle, so every handler can use it:

```v no_run
import veb
import db.sqlite

pub struct Context {
	veb.Context
}

pub struct App {
mut:
	db sqlite.DB
}

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

@['/hello/:name']
fn (mut app App) hello(mut ctx Context, name string) veb.Result {
	return ctx.text('Hello, ${name}!')
}

@['/users']
fn (mut app App) users(mut ctx Context) veb.Result {
	users := sql app.db {
		select from User
	} or { []User{} }
	return ctx.json(users)
}

@['/users'; post]
fn (mut app App) create_user(mut ctx Context) veb.Result {
	name := ctx.form['name']
	if name == '' {
		return ctx.request_error('name is required')
	}
	user := User{ name: name }
	sql app.db {
		insert user into User
	} or { return ctx.server_error(err.msg()) }
	return ctx.redirect('/users', typ: .see_other)
}

fn main() {
	mut app := &App{
		db: sqlite.connect('app.db')!
	}
	sql app.db {
		create table User
	} or { panic(err) }
	veb.run[App, Context](mut app, 8080)
}
```

Read the pieces in order:

- `db: sqlite.connect('app.db')!` opens the file, creating it if needed. In
  `main` an error is fatal, so `!` is acceptable; inside a handler it is not.
- `create table User` runs once at startup; running it again on an existing
  database is safe, so a restart does not need a fresh file. Real apps grow a
  migration step here, but this is enough for the project.
- A path parameter arrives as a normal function argument: `:name` becomes
  `name string`.
- `ctx.form['name']` reads the POST body field. An empty value gets a 400
  response from `ctx.request_error` instead of a database row.
- `ctx.redirect('/users', typ: .see_other)` answers with a 303, so the
  browser turns the POST into a GET of the list.

With the server running, the routes answer like this:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```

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
For real pages, Veb supports V templates with `$tmpl`, covered in Chapter 15.
A directory of CSS and images can be mounted with
`app.mount_static_folder_at(dir, '/assets')`.

**Deploying it.** A V web server is a single binary. Build it with `-prod`,
put `app.db` on a persistent volume, and read
[Chapter 21](ch21-cross-compilation-and-deployment.md) for containers and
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
