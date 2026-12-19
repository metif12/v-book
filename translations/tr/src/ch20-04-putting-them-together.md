# Putting Them Together

`App` veritabanı tutamacına sahiptir, böylece her işleyici onu kullanabilir:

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

Parçaları sırayla okuyun:

- `db: sqlite.connect('app.db')!` dosyayı açar, gerekirse oluşturur. `main`
  içinde bir hata ölümcüldür, yani `!` kabul edilebilir; bir işleyicinin içinde
  değildir.
- `create table User` başlangıçta bir kez çalışır; var olan bir veritabanında
  tekrar çalıştırmak güvenlidir, yani bir yeniden başlatma taze bir dosya
  gerektirmez. Gerçek uygulamalar burada bir migration adımı büyütür, ama bu
  proje için yeterlidir.
- Bir yol parametresi normal bir fonksiyon argümanı olarak gelir: `:name`,
  `name string` olur.
- `ctx.form['name']` POST gövdesi alanını okur. Boş bir değer, veritabanı
  satırı yerine `ctx.request_error`'dan 400 yanıtı alır.
- `ctx.redirect('/users', typ: .see_other)` 303 ile yanıtlar, böylece tarayıcı
  POST'u listenin bir GET'ine çevirir.

Sunucu çalışırken rotalar şöyle yanıtlar:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```
