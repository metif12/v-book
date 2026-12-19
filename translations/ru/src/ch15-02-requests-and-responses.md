# Requests and Responses

Атрибут может назвать один или несколько методов. Маршрут без атрибута метода
отвечает только на `GET`-запросы:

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

Для `POST`, `PUT` и `PATCH` декодированные поля формы лежат в `ctx.form`, а загруженные
файлы - в `ctx.files`. Сырой запрос доступен как `ctx.req`, поэтому `ctx.req.method`,
`ctx.req.url` и `ctx.req.header` доступны всегда.

## JSON-ответы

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

`ctx.json(value)` кодирует значение V как JSON и устанавливает
`Content-Type: application/json`. Ответ для маршрута выше компактен:
`[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty` - вариант
с отступами.
