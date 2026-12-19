# A First App

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Hello, veb!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

四部分构成这个应用：

- `App` 持有整个进程生命周期的状态——数据库句柄、
  配置值、计数器。
- `Context` 为每个请求创建，并且必须内嵌 `veb.Context`。它持有
  请求、响应，以及你为每个请求附加的任何东西。
- 路由是 `App` 上带路径属性的方法。处理函数接收
  `mut ctx Context` 并返回 `veb.Result`。
- `veb.run[App, Context](mut app, 8080)` 启动服务器并永久阻塞。

漏掉 `veb.Context` 的内嵌是编译错误，而不是运行时错误：

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

## 路由、路径参数与查询字符串

写成 `:name` 的路径段会成为同名处理函数参数。
参数可以是 `string`、整数或 `bool`；veb 会转换 URL 中的文本，
并在转换失败时回答 `400 Bad Request`。

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/users/:id']
fn (app App) user(mut ctx Context, id int) veb.Result {
	return ctx.text('User ${id}')
}

@['/search']
fn (app App) search(mut ctx Context) veb.Result {
	q := ctx.query['q'] or { '(none)' }
	return ctx.text('Search: ${q}')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`/users/42` 以 `id == 42` 调用 `user`；`/users/abc` 得到 400。`/search?q=v`
从 `ctx.query` 读取查询值，它是一个 `map[string]string`。不带 `q` 的
`/search` 请求走 `or` 分支。

没有路径属性的方法仍会按名字路由：`fn (app App)
auto(...)` 在 `/auto` 应答。
