# Requests and Responses

属性可以命名一个或多个方法。没有方法属性的路由
只应答 `GET` 请求：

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

对于 `POST`、`PUT` 和 `PATCH`，解码后的表单字段在 `ctx.form` 中，
上传的文件在 `ctx.files` 中。原始请求在 `ctx.req` 上，所以 `ctx.req.method`、
`ctx.req.url` 和 `ctx.req.header` 总是可用。

## JSON 响应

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

`ctx.json(value)` 把 V 值编码为 JSON 并设置
`Content-Type: application/json`。上面路由的响应是紧凑的：
`[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`。`ctx.json_pretty` 是
缩进版本。
