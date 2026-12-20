# Requisições e respostas

Um atributo pode nomear um ou mais métodos. Uma rota sem atributo de método
responde só a requisições `GET`:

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

Para `POST`, `PUT` e `PATCH`, campos de formulário decodificados estão em `ctx.form` e arquivos
enviados estão em `ctx.files`. A requisição bruta está em `ctx.req`, então `ctx.req.method`,
`ctx.req.url` e `ctx.req.header` estão sempre disponíveis.

## Respostas JSON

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

`ctx.json(value)` codifica um valor V como JSON e define
`Content-Type: application/json`. A resposta para a rota acima é compacta:
`[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty` é a
variante indentada.
