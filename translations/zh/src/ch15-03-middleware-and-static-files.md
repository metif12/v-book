# Middleware and Static Files

中间件围绕每个路由（或选定的路由）运行。在应用中内嵌
`veb.Middleware[Context]`，写一个接收你的上下文
并返回 `bool` 的函数，然后注册它：

```v no_run
import veb

struct App {
	veb.Middleware[Context]
}

struct Context {
	veb.Context
}

fn log_request(mut ctx Context) bool {
	println('${ctx.req.method} ${ctx.req.url}')
	return true
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Hello, veb!')
}

fn main() {
	mut app := &App{}
	app.use(handler: log_request)
	veb.run[App, Context](mut app, 8080)
}
```

返回 `true` 继续到路由，返回 `false` 则在中间件发出自己的响应后停止。
`app.use(handler: ..., after: true)` 在路由之后而不是之前运行该函数；
`app.route_use('/admin', handler: ...)` 把它限制到某个路由。如果应用没有内嵌
`veb.Middleware[Context]`，编译器会报告
`` unknown method or field: `App.use` ``。

## 静态文件

内嵌 `veb.StaticHandler` 并挂载一个目录：

```v no_run
import veb

struct App {
	veb.StaticHandler
}

struct Context {
	veb.Context
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Static file server')
}

fn main() {
	mut app := &App{}
	app.mount_static_folder_at('public', '/assets') or {
		eprintln('cannot serve assets: ${err}')
		return
	}
	veb.run[App, Context](mut app, 8080)
}
```

这样 `public/style.css` 就在 `/assets/style.css` 提供。`handle_static('public',
false)` 以文件夹自己的名字挂载（`/public/...`），传入 `true`
则挂载到站点根。两者都返回 Result，因为目录必须
存在且可读。
