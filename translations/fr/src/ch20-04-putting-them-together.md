# Putting Them Together

`App` possède le descripteur de base de données, donc chaque gestionnaire peut l'utiliser :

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

Lisez les pièces dans l'ordre :

- `db: sqlite.connect('app.db')!` ouvre le fichier, le créant au besoin. Dans `main`, une erreur est fatale, donc `!` est acceptable ; dans un gestionnaire, il ne l'est pas.
- `create table User` s'exécute une fois au démarrage ; la relancer sur une base existante est sans danger, donc un redémarrage n'a pas besoin d'un fichier neuf. Les vraies applications font grandir une étape de migration ici, mais c'est suffisant pour le projet.
- Un paramètre de chemin arrive comme un argument de fonction normal : `:name` devient `name string`.
- `ctx.form['name']` lit le champ du corps POST. Une valeur vide reçoit une réponse 400 de `ctx.request_error` au lieu d'une ligne en base.
- `ctx.redirect('/users', typ: .see_other)` répond avec un 303, donc le navigateur transforme le POST en GET de la liste.

Avec le serveur en marche, les routes répondent ainsi :

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```
