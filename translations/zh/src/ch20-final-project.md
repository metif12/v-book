# 第 20 章：最终项目：Web 应用

本章端到端构建一个小型 Web 应用：一个由 [Veb](ch15-veb-web-framework.md)
提供服务、以 SQLite 为后端的用户目录。这是
路由、JSON、表单、数据库和错误处理在一个程序中相遇的项目
——也是本书其余部分的习惯决定结果是否愉快的项目。

应用有四条路由：

- `GET /` - 一个欢迎页
- `GET /hello/:name` - 一个路径参数
- `GET /users` - 以 JSON 返回用户列表
- `POST /users` - 从表单字段创建一个用户

数据库是单个文件 `app.db`，首次运行时创建。

## 项目设置

```bash
mkdir myapp
cd myapp
v init
```

`veb` 和 `db.sqlite` 都随 V 提供，所以无需安装。保留
生成的 `v.mod` 并替换 `main.v`。

## 数据库层

V 的 ORM 把结构体变成表。`@[primary; sql: serial]` 让 `id` 成为
自增主键：

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

一个完整的程序，涵盖建表、插入、查询、更新和
删除——`:memory:` 让它不落文件系统：

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

fn main() {
	mut db := sqlite.connect(':memory:')!
	sql db {
		create table User
	}!
	alice := User{ name: 'Alice', email: 'alice@example.com' }
	bob := User{ name: 'Bob', email: 'bob@example.com' }
	sql db {
		insert alice into User
	}!
	sql db {
		insert bob into User
	}!

	for u in sql db {
		select from User
	}! {
		println('${u.id} ${u.name} ${u.email}')
	}

	sql db {
		update User set name = 'Alicia' where id == 1
	}!
	one := sql db {
		select from User where id == 1
	}!
	println(one[0].name)

	sql db {
		delete from User where id == 2
	}!
	println(db.q_int('select count(*) from User')!)
}
```
```output
1 Alice alice@example.com
2 Bob bob@example.com
Alicia
1
```

三条要牢记的规则：

- `sql db { ... }` 表达式返回 result；`!` 传播错误，
  `or { ... }` 处理它。
- `insert` 接受变量，而不是结构体字面量。先赋值。
- 当 ORM 不够用时，`db.q_int('select ...')` 触及原始 SQL 逃生口。
  它也返回 result。

## Web 层

Veb 在[第 15 章](ch15-veb-web-framework.md)中讲过；简短版本是：
一个内嵌 `veb.Context` 的 `Context` 结构体、一个持有共享
状态的 `App` 结构体，以及带路由属性注解的方法：

```v no_run
import veb

struct Context {
	veb.Context
}

struct App {}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`veb.run` 启动服务器且永不返回，这就是这些块被
标记为 `v no_run` 的原因：`v -check` 仍会编译它们，但运行其中一个会
永远阻塞。

上下文参数必须是 `mut`——响应方法通过它写入——
处理函数返回 `veb.Result`，也就是 `ctx.text`、`ctx.json`
之类产生的东西。

## 把它们放在一起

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

## 深入

**JSON 就是结构体。** `ctx.json(users)` 序列化 `[]User` 切片，
键就是字段名，所以为 API 塑造的结构体就是 API
文档。

**查询字符串是映射。** `ctx.query` 持有 URL 参数——
`/search?q=v` 给出 `ctx.query['q'] == 'v'`——而 `ctx.form` 持有
请求体。不要在 GET 上使用 `form`。

**错误就是响应。** `ctx.request_error(msg)` 发送 400，
`ctx.server_error(msg)` 发送 500，两者都返回 `veb.Result`，所以处理函数可以
`return` 它们。返回 `ctx.text` 的处理函数默认应答 200。

**一个连接，许多请求。** `App` 被每个请求共享，而
`sqlite.DB` 是一个句柄。在 `main` 中打开一次，而不是每个请求打开一次，
并保持写入简短——SQLite 一次只允许一个写者。

**原始 SQL 是锋利工具。** ORM 会参数化值。用用户输入拼接查询字符串
——`db.exec("select * from User where name = '${name}'")`
——正是 SQL 注入的来源；把用户数据挡在 SQL 文本之外。

**提供 HTML 和文件。** `ctx.html('<h1>Users</h1>')` 直接发送 HTML。
对于真正的页面，Veb 支持用 `$tmpl` 的 V 模板，在第 15 章讲过。
CSS 和图片目录可以用
`app.mount_static_folder_at(dir, '/assets')` 挂载。

**部署它。** V Web 服务器是单个二进制文件。用 `-prod` 构建它，
把 `app.db` 放在持久卷上，关于容器和交叉构建请阅读
[第 21 章](ch21-cross-compilation-and-deployment.md)。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | 编译错误：`veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | 编译错误：`ORM insert requires a variable; assign the struct literal to a variable first` | 先 `u := User{...}`，再 `insert u into User` |
| 忽略 `sqlite` 的 result | 编译错误：调用返回 result，必须处理 | 加上 `!` 或 `or { ... }` |
| 忘记 `create table` | V panic：`no such table: user` | 启动时创建 schema |
| 在 GET 上读取 `ctx.form` | 没有设置表单数据 | URL 用 `ctx.query` |
| 每个请求打开一次 DB | 每个请求一个连接，没有共享状态 | 在 `App` 中放一个 `sqlite.DB` |
| 用用户输入构建 SQL | SQL 注入 | 使用 ORM 或参数 |

## 参考

| 部分 | 形式 |
|---|---|
| 路由 | 方法上方的 `@['/path']` |
| 带方法的路由 | `@['/path'; post]` |
| 路径参数 | `@['/users/:id']`，处理函数参数 `id string` |
| 应用 | `veb.run[App, Context](mut app, port)` |
| 文本 / HTML / JSON | `ctx.text(s)`、`ctx.html(s)`、`ctx.json(v)` |
| 错误 | `ctx.request_error(msg)`、`ctx.server_error(msg)` |
| 重定向 | `ctx.redirect(url, typ: .see_other)` |
| 表单 / 查询 | `ctx.form['name']`、`ctx.query['q']` |
| 表 | `struct User { id int @[primary; sql: serial] ... }` |
| SQL 块 | `sql db { select from User where id == 1 }!` |
| 原始 SQL | `db.exec(sql)!`、`db.q_int(sql)!` |

## 练习

1. 添加 `GET /users/:id`，以 JSON 返回一个用户，id 不存在时返回 404。
2. 给创建路由添加 `email` 表单字段，并用 `ctx.request_error` 拒绝没有 `@` 的地址。
3. 用 `ctx.html` 把用户列表渲染成 HTML 表格，并从页面链接到 JSON
   端点。

你现在已经构建了一个真正的全栈 V 程序：带类型的数据库层、
一个 Web 服务器和一个 API。接下来的两章把它走完剩下的路——
为其他机器构建二进制文件，并让它们变快。
