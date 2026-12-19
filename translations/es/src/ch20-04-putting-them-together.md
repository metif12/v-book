# Putting Them Together

El `App` posee el handle de base de datos, así que cada handler puede usarlo:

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

Lee las piezas en orden:

- `db: sqlite.connect('app.db')!` abre el archivo, creándolo si hace falta. En `main` un error es fatal, así que `!` es aceptable; dentro de un handler no lo es.
- `create table User` se ejecuta una vez al arrancar; ejecutarlo de nuevo sobre una base de datos existente es seguro, así que un reinicio no necesita un archivo nuevo. Las apps reales hacen crecer aquí un paso de migración, pero esto basta para el proyecto.
- Un parámetro de ruta llega como un argumento de función normal: `:name` se convierte en `name string`.
- `ctx.form['name']` lee el campo del cuerpo POST. Un valor vacío recibe una respuesta 400 de `ctx.request_error` en lugar de una fila en la base de datos.
- `ctx.redirect('/users', typ: .see_other)` responde con un 303, así el navegador convierte el POST en un GET de la lista.

Con el servidor en marcha, las rutas responden así:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```
