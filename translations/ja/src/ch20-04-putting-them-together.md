# Putting Them Together

`App`がデータベースのハンドルを所有するので、すべてのハンドラがそれを使えます：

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

部分を順に読んでください：

- `db: sqlite.connect('app.db')!`はファイルを開き、必要なら作ります。`main`ではエラーは致命的なので`!`は許されますが、ハンドラの中ではそうではありません。
- `create table User`は起動時に1回走ります。既存のデータベースに対してもう一度実行しても安全なので、再起動に新しいファイルは要りません。本物のアプリはここでマイグレーションのステップを育てますが、このプロジェクトにはこれで十分です。
- パスパラメータは普通の関数引数として届きます：`:name`は`name string`になります。
- `ctx.form['name']`はPOSTの本文のフィールドを読みます。空の値にはデータベースの行ではなく`ctx.request_error`から400のレスポンスが返ります。
- `ctx.redirect('/users', typ: .see_other)`は303で答え、ブラウザがPOSTをリストのGETに変えます。

サーバーが動いていれば、ルートはこう答えます：

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```
