# Putting Them Together

Die `App` besitzt das Datenbank-Handle, sodass jeder Handler es verwenden kann:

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

Lesen Sie die Teile der Reihe nach:

- `db: sqlite.connect('app.db')!` öffnet die Datei und erzeugt sie bei Bedarf. In `main` ist ein Fehler fatal, `!` ist also akzeptabel; innerhalb eines Handlers ist es das nicht.
- `create table User` läuft einmal beim Start; es erneut auf einer bestehenden Datenbank auszuführen ist sicher, ein Neustart braucht also keine frische Datei. Echte Apps bauen hier einen Migrationsschritt ein, aber für das Projekt reicht das.
- Ein Pfadparameter kommt als normales Funktionsargument an: `:name` wird zu `name string`.
- `ctx.form['name']` liest das Feld des POST-Bodys. Ein leerer Wert bekommt eine 400-Antwort von `ctx.request_error` statt einer Datenbankzeile.
- `ctx.redirect('/users', typ: .see_other)` antwortet mit einer 303, der Browser macht aus dem POST also ein GET der Liste.

Mit laufendem Server antworten die Routen so:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```
