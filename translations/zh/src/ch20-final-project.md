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

## In this chapter

- [Project Setup](ch20-01-project-setup.md)
- [The Database Layer](ch20-02-the-database-layer.md)
- [The Web Layer](ch20-03-the-web-layer.md)
- [Putting Them Together](ch20-04-putting-them-together.md)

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
