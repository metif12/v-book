# Putting Them Together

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
