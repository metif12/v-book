# Menggabungkan semuanya

`App` memiliki handle database, jadi setiap handler bisa memakainya:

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

Baca bagian-bagiannya berurutan:

- `db: sqlite.connect('app.db')!` membuka file, membuatnya jika perlu. Di `main` sebuah error bersifat fatal, jadi `!` bisa diterima; di dalam handler tidak.
- `create table User` berjalan sekali saat startup; menjalankannya lagi pada database yang sudah ada aman, jadi restart tidak butuh file baru. Aplikasi sungguhan menumbuhkan langkah migrasi di sini, tetapi ini cukup untuk proyeknya.
- Parameter path datang sebagai argumen fungsi biasa: `:name` menjadi `name string`.
- `ctx.form['name']` membaca field body POST. Nilai kosong mendapat respons 400 dari `ctx.request_error` alih-alih baris database.
- `ctx.redirect('/users', typ: .see_other)` menjawab dengan 303, jadi browser mengubah POST menjadi GET daftar.

Dengan server berjalan, route-nya menjawab seperti ini:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```
