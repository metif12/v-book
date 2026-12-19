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

4つの部品がアプリを作ります：

- `App`はプロセス全体に生きる状態を保持します - データベースのハンドル、設定値、カウンタ。
- `Context`はリクエストごとに作られ、`veb.Context`を埋め込まなければなりません。リクエスト、レスポンス、リクエストごとに付けるものを保持します。
- ルートはパス属性を持つ`App`のメソッドです。ハンドラは`mut ctx Context`を受け取り、`veb.Result`を返します。
- `veb.run[App, Context](mut app, 8080)`がサーバーを開始し、永久にブロックします。

`veb.Context`の埋め込みを省くのは、実行時ではなくコンパイル時のエラーです：

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

## ルート、パスパラメータ、クエリ文字列

`:name`と書いたパスセグメントは、同じ名前のハンドラ引数になります。引数は`string`、整数、`bool`のいずれかで、vebはURLからのテキストを変換し、変換に失敗すると`400 Bad Request`で答えます。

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

`/users/42`は`id == 42`で`user`を呼び、`/users/abc`は400になります。`/search?q=v`は`ctx.query` - `map[string]string` - からクエリの値を読みます。`q`なしの`/search`へのリクエストは`or`の分岐を取ります。

パス属性のないメソッドも、その名前でルーティングされます：`fn (app App) auto(...)`は`/auto`で答えます。
