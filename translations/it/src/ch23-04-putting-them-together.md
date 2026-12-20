# Mettere tutto insieme

`App` possiede l'handle del database, così ogni handler può usarlo:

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

Leggi i pezzi in ordine:

- `db: sqlite.connect('app.db')!` apre il file, creandolo se serve. In
  `main` un errore è fatale, quindi `!` è accettabile; dentro un handler no.
- `create table User` gira una volta all'avvio; eseguirla di nuovo su un
  database esistente è sicuro, quindi un riavvio non ha bisogno di un file nuovo. Le vere app
  fanno crescere qui un passo di migrazione, ma questo basta per il progetto.
- Un parametro di percorso arriva come normale argomento di funzione: `:name` diventa
  `name string`.
- `ctx.form['name']` legge il campo del corpo POST. Un valore vuoto ottiene una
  risposta 400 da `ctx.request_error` invece di una riga nel database.
- `ctx.redirect('/users', typ: .see_other)` risponde con un 303, così il
  browser trasforma il POST in un GET della lista.

Con il server in esecuzione, le route rispondono così:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```
