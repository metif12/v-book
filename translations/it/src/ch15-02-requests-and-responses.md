# Requests and Responses

Un attributo può nominare uno o più metodi. Una route senza attributo di metodo
risponde solo alle richieste `GET`:

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/login'; get; post]
fn (app App) login(mut ctx Context) veb.Result {
	if ctx.req.method == .get {
		return ctx.html('<form method="post"><input name="user"></form>')
	}
	user := ctx.form['user'] or { 'anonymous' }
	return ctx.redirect('/welcome?user=${user}', typ: .see_other)
}

@['/welcome']
fn (app App) welcome(mut ctx Context) veb.Result {
	ctx.res.set_status(.accepted)
	return ctx.text('welcome')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

Per `POST`, `PUT` e `PATCH`, i campi form decodificati sono in `ctx.form` e i file caricati
sono in `ctx.files`. La richiesta grezza è su `ctx.req`, quindi `ctx.req.method`,
`ctx.req.url` e `ctx.req.header` sono sempre disponibili.

## Risposte JSON

```v no_run
import veb

struct User {
	id   int
	name string
}

struct App {}

struct Context {
	veb.Context
}

@['/api/users']
fn (app App) users(mut ctx Context) veb.Result {
	users := [
		User{id: 1, name: 'Alice'},
		User{id: 2, name: 'Bob'},
	]
	return ctx.json(users)
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`ctx.json(value)` codifica un valore V come JSON e imposta
`Content-Type: application/json`. La risposta per la route sopra è compatta:
`[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty` è la variante
indentata.
