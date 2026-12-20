# Peticiones y respuestas

Un atributo puede nombrar uno o varios métodos. Una ruta sin atributo de método responde solo a peticiones `GET`:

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

Para `POST`, `PUT` y `PATCH`, los campos de formulario decodificados están en `ctx.form` y los archivos subidos en `ctx.files`. La petición cruda está en `ctx.req`, así que `ctx.req.method`, `ctx.req.url` y `ctx.req.header` siempre están disponibles.

## Respuestas JSON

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

`ctx.json(value)` codifica un valor V como JSON y establece `Content-Type: application/json`. La respuesta de la ruta de arriba es compacta: `[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty` es la variante indentada.
