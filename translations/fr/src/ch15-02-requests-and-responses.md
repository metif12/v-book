# Requests and Responses

Un attribut peut nommer une ou plusieurs méthodes. Une route sans attribut de méthode ne répond qu'aux requêtes `GET` :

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

Pour `POST`, `PUT` et `PATCH`, les champs de formulaire décodés sont dans `ctx.form` et les fichiers téléversés dans `ctx.files`. La requête brute est dans `ctx.req`, donc `ctx.req.method`, `ctx.req.url` et `ctx.req.header` sont toujours disponibles.

## Réponses JSON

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

`ctx.json(value)` encode une valeur V en JSON et définit `Content-Type: application/json`. La réponse de la route ci-dessus est compacte : `[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty` est la variante indentée.
