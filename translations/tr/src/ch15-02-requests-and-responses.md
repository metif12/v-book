# Requests and Responses

Bir nitelik bir ya da daha fazla metot adlandırabilir. Metot niteliği olmayan bir
rota yalnızca `GET` isteklerine yanıt verir:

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

`POST`, `PUT` ve `PATCH` için çözülen form alanları `ctx.form` içinde ve yüklenen dosyalar `ctx.files` içindedir. Ham istek `ctx.req` üzerindedir, yani `ctx.req.method`, `ctx.req.url` ve `ctx.req.header` her zaman erişilebilirdir.

## JSON yanıtları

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

`ctx.json(value)` bir V değerini JSON olarak kodlar ve
`Content-Type: application/json` ayarlar. Yukarıdaki rotanın yanıtı derlidir:
`[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty` girintili sürümüdür.
