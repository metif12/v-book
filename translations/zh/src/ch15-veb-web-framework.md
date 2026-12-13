# 第 15 章：Veb Web 框架

`veb` 是 V 的 Web 框架，随标准库一起发布。它取代了
较旧的 `vweb` 框架，后者已不再是 vlib 的一部分。它在一个小巧的 API 中
提供路由表、带类型的路径参数、JSON 和 HTML 响应、中间件、静态
文件服务以及编译期模板。一个应用是一个结构体，
一个请求是一个结构体，一个路由是带属性的方法。整个东西
编译成单个二进制文件，模板也包含在内。

本页中启动服务器的示例会被编译但不运行
（`v no_run`），因为服务器会阻塞直到被停止。

## 基础

### 第一个应用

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

### 路由、路径参数与查询字符串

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

### HTTP 方法与表单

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

### JSON 响应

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

### 中间件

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

### 静态文件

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

### 模板

V 模板是编译的，不是解释的。`$tmpl` 在编译期读取文件
并把它变成代码，所以损坏的模板是编译器错误：

```v ignore
struct Page {
	title string
	body  string
}

@['/page']
fn (app App) page(mut ctx Context) veb.Result {
	page := Page{
		title: 'My Page'
		body:  'Welcome to Veb templates!'
	}
	return ctx.html($tmpl('templates/page.html', page))
}
```

```v ignore
<h1>@page.title</h1>
<p>@page.body</p>
```

在模板内部，`@page.title` 读取传给 `$tmpl` 的结构体的字段。
模板文件必须在程序编译时存在；这就是为什么本书中
这个示例被标记为 `v ignore`——该片段没有自己的模板
文件。当页面不需要模板文件时，
`ctx.html('<h1>Hello</h1>')` 直接写入 HTML。

## 深入

### 应用状态与请求状态

`App` 被每个请求共享，所以它是存放长期状态的地方。处理函数的
接收者决定如何访问它：`fn (app App)` 得到结构体的副本（对小型结构体
开销很小），`fn (app &App)` 按引用读取它，`fn (mut app App)` 允许
处理函数修改它。`Context` 是每个请求一份：把属于单个请求的值
放在那里，例如解码后的用户或解析后的表单。

### 路由匹配

更具体的路由胜过较不具体的路由。当 `/priority/static`
和 `/priority/:name` 同时定义时，`/priority/static` 走静态路由，
`/priority/other` 走参数路由。末尾的 `:path...` 匹配
URL 的其余部分，包含开头的斜杠：

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c` 到达时是 `path == '/a/b/c'`。没有路由匹配的请求会得到 veb 的
404 页面；`ctx.not_found()` 让你在兜底路由中自己发送它。

### 可能失败的处理函数

处理函数可以返回 `!veb.Result`。返回错误会发送错误
响应：默认是 `500` 加 JSON 内容类型，如果你先设置了
`ctx.res.set_status`，则用你设置的状态码；当错误本身携带状态码时
也使用它——用 `os.read_file` 读取缺失的文件会回答 `404`。

```v no_run
import os
import veb

struct App {}

struct Context {
	veb.Context
}

@['/read/:path']
fn (app App) read_file(mut ctx Context, path string) !veb.Result {
	content := os.read_file(path)!
	return ctx.text(content)
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`os.read_file(path)` 上的 `!` 把失败传播给 veb；处理函数中没有
`or` 块。

### `run` 与 `run_at`

`veb.run[App, Context](mut app, port)` 是简短形式：它调用 `run_at`，
服务器无法启动时 panic。`veb.run_at` 接受具名的 `RunParams` 并
返回 Result，所以你可以自己处理端口被占用：

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### 响应的细节

`veb.Result` 是一个不透明的标记结构体：处理函数填充 `ctx.res`（一个
`http.Response`），通常通过 `ctx.text()` 之类的方法，然后返回它。

| 调用 | 效果 |
|---|---|
| `ctx.text(s)` | 200，`text/plain`，正文为 `s` |
| `ctx.html(s)` | 200，`text/html`，正文为 `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200，`application/json` |
| `ctx.file(path)` | 发送文件，内容类型自动猜测 |
| `ctx.no_content()` | 204，无正文 |
| `ctx.redirect(url, typ: .see_other)` | 303 重定向到 `url`（其他类型：`.found`、`.moved_permanently`、`.temporary_redirect`、`.permanent_redirect`） |
| `ctx.res.set_status(.not_found)` | 修改响应的状态码 |
| `ctx.set_header(.content_type, 'text/csv')` | 设置标准头 |
| `ctx.set_custom_header('X-Id', '7') or {}` | 设置任意头 |
| `ctx.set_cookie(http.Cookie{ ... })` | 添加 `Set-Cookie` 头 |
| `ctx.get_cookie('token') or { '' }` | 从请求中读取 cookie |

### 并发与服务器

`veb.run` 会阻塞，所以任何必须与服务器并行发生的事情都必须在它
之前启动——或在中间件或处理函数中启动。处理函数本身可以使用
上一章的并发工具：用 `spawn` 启动后台工作，小心共享应用状态，
并记住 `App` 跨请求共享，而 `Context` 不是。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| `Context` 没有内嵌 `veb.Context` | 关于不支持的上下文类型的编译错误 | 内嵌 `veb.Context` |
| 注册中间件却没有内嵌 `veb.Middleware[Context]` | 编译错误：未知方法 `App.use` | 内嵌中间件结构体 |
| 启动服务器却没有 `veb.run` | 程序能编译、什么也不做、然后退出 | 调用 `veb.run[App, Context](mut app, port)` |
| 不用 `or` 读取缺失的查询值 | 你得到映射的零值（`''`），而不是错误 | 使用 `ctx.query['q'] or { default }` |
| 路径参数类型错误 | 运行时 `400 Bad Request` | 使用 `string`、整数或 `bool` |
| 以为 `v` 块中的文件会运行服务器 | 该块会永久阻塞 | 把服务器示例标记为 `v no_run` |
| 挂载不存在的目录 | `mount_static_folder_at` 返回错误 | 处理 `or` 分支 |

## 参考

路由属性：

| 属性 | 含义 |
|---|---|
| `@['/path']` | `/path` 上的 GET 路由 |
| `@['/path'; post]` | 仅 POST |
| `@['/path'; get; post]` | 两种方法 |
| `@[get]` | 仅方法属性，路径来自函数名 |
| `@['/users/:id']` | 作为参数传递的路径参数 |
| `@['/:path...']` | 兜底参数 |

Context 成员：

| 成员 | 类型 / 用途 |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | URL 参数的 `map[string]string` |
| `ctx.form` | 解码后表单字段的 `map[string]string` |
| `ctx.files` | 上传的文件 |
| `ctx.text/html/json/file/no_content` | 构建响应 |
| `ctx.redirect` | 重定向响应 |
| `ctx.ip()` | 服务器看到的客户端地址 |

要内嵌的应用结构体：

| 结构体 | 给应用提供 |
|---|---|
| `veb.Middleware[Context]` | `use`、`route_use` |
| `veb.StaticHandler` | 静态文件服务 |

## 练习

1. 添加一个 `/hello/:name` 路由，应答 `Hello, <name>!`，再添加一个 `/hello`
   路由，应答 `Hello, stranger!`。
2. 写一个中间件，在 `App` 字段中统计请求数，并在
   `X-Request-Count` 头中返回计数。
3. 在 `/assets` 提供 `public` 文件夹，添加 `index.html`，并让 `/`
   重定向到 `/assets/index.html`。

## 下一步

[第 16 章：C 语言互操作](ch16-c-interop.md)
