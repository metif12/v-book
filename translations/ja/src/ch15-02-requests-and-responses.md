# Requests and Responses

属性は1つ以上のメソッドを名指せます。メソッド属性のないルートは`GET`リクエストにだけ答えます：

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

`POST`、`PUT`、`PATCH`では、デコードされたフォームのフィールドが`ctx.form`に、アップロードされたファイルが`ctx.files`にあります。生のリクエストは`ctx.req`にあるので、`ctx.req.method`、`ctx.req.url`、`ctx.req.header`は常に使えます。

## JSONレスポンス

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

`ctx.json(value)`はVの値をJSONにエンコードし、`Content-Type: application/json`を設定します。上のルートへのレスポンスはコンパクトです：`[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`。`ctx.json_pretty`はインデントされた変種です。
