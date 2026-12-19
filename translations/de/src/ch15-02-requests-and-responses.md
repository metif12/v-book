# Requests and Responses

Ein Attribut kann eine oder mehrere Methoden nennen. Eine Route ohne Methodenattribut beantwortet nur `GET`-Anfragen:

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

Für `POST`, `PUT` und `PATCH` liegen dekodierte Formularfelder in `ctx.form` und hochgeladene Dateien in `ctx.files`. Die rohe Anfrage steht in `ctx.req`, `ctx.req.method`, `ctx.req.url` und `ctx.req.header` sind also immer verfügbar.

## JSON-Antworten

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

`ctx.json(value)` kodiert einen V-Wert als JSON und setzt `Content-Type: application/json`. Die Antwort für die Route oben ist kompakt: `[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty` ist die eingerückte Variante.
