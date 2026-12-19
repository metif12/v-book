# Putting Them Together

`App` 拥有数据库句柄，所以每个处理函数都能使用它：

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

按顺序阅读各部分：

- `db: sqlite.connect('app.db')!` 打开文件，必要时创建它。在
  `main` 中错误是致命的，所以 `!` 可以接受；在处理函数中则不行。
- `create table User` 在启动时运行一次；在已有数据库上
  再次运行是安全的，所以重启不需要新文件。真实应用会在这里
  增加迁移步骤，但对这个项目来说已经够了。
- 路径参数作为普通函数参数到达：`:name` 变成
  `name string`。
- `ctx.form['name']` 读取 POST 正文中的字段。空值会通过
  `ctx.request_error` 得到 400 响应，而不是写入数据库行。
- `ctx.redirect('/users', typ: .see_other)` 以 303 应答，所以
  浏览器把 POST 变成对列表的 GET。

服务器运行时，各路由的应答如下：

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```
