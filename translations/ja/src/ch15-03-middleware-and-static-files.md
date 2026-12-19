# Middleware and Static Files

ミドルウェアはすべてのルートの周りで（または選んだルートの周りで）走ります。アプリに`veb.Middleware[Context]`を埋め込み、あなたのcontextを受け取り`bool`を返す関数を書き、登録します：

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

ルートへ続行するには`true`を、ミドルウェアが自分のレスポンスを送った後に止めるには`false`を返します。`app.use(handler: ..., after: true)`はルートの前にではなく後にその関数を走らせ、`app.route_use('/admin', handler: ...)`はそれをルートに限定します。アプリが`veb.Middleware[Context]`を埋め込んでいないと、コンパイラは`` unknown method or field: `App.use` ``と報告します。

## 静的ファイル

`veb.StaticHandler`を埋め込み、ディレクトリをマウントします：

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

すると`public/style.css`は`/assets/style.css`で配信されます。`handle_static('public', false)`はフォルダを自分の名前の下（`/public/...`）にマウントし、`true`を渡すとサイトのルートにマウントします。どちらもResultを返します。ディレクトリが存在して読めなければならないからです。
