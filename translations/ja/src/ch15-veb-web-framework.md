# 第15章：Veb Webフレームワーク

`veb`はVのWebフレームワークで、標準ライブラリに同梱されています。もはやvlibの一部ではない古い`vweb`フレームワークに代わります。ルート表、型付きのパスパラメータ、JSONとHTMLのレスポンス、ミドルウェア、静的ファイルの配信、コンパイル時のテンプレートを1つの小さなAPIで与えます。アプリはstruct、リクエストはstruct、ルートは属性付きのメソッドです。すべて - テンプレートも含めて - 1つのバイナリにコンパイルされます。

このページでサーバーを起動する例は、サーバーが止められるまでブロックするので、コンパイルされますが実行されません（`v no_run`）。


## In this chapter

- [A First App](ch15-01-a-first-app.md)
- [Requests and Responses](ch15-02-requests-and-responses.md)
- [Middleware and Static Files](ch15-03-middleware-and-static-files.md)
- [Templates](ch15-04-templates.md)
- [Dependency Injection](ch15-05-dependency-injection.md)

## さらに深く

### アプリの状態とリクエストの状態

`App`はすべてのリクエストに共有されるので、長生きする状態の場所です。ハンドラのレシーバがアクセスの仕方を決めます：`fn (app App)`はstructのコピーを得（小さなstructなら安価）、`fn (app &App)`は参照で読み、`fn (mut app App)`はハンドラが変更できるようにします。`Context`はリクエストごとです：1つのリクエストに属する値、たとえばデコードしたユーザーやパースしたフォームをそこに置いてください。

### ルートのマッチング

より具体的なルートがより一般的なものに勝ちます。`/priority/static`と`/priority/:name`の両方が定義されているなら、`/priority/static`は静的なルートへ、`/priority/other`はパラメータのルートへ行きます。末尾の`:path...`はURLの残りにマッチし、先頭のスラッシュも含みます：

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c`は`path == '/a/b/c'`として届きます。どのルートにもマッチしなかったリクエストはvebの404ページを得ます。`ctx.not_found()`はキャッチオールのルートから自分で送るものです。

### 失敗しうるハンドラ

ハンドラは`!veb.Result`を返してもかまいません。エラーを返すとエラーのレスポンスを送ります：デフォルトでは`500`とJSONのコンテンツタイプ、先に`ctx.res.set_status`で設定していればそのステータス、エラーがステータスを持っていればそれを伴います - `os.read_file`で読んだ存在しないファイルは`404`で答えます。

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

`os.read_file(path)`の`!`が失敗をvebへ伝播します。ハンドラに`or`ブロックはありません。

### `run`と`run_at`

`veb.run[App, Context](mut app, port)`は短い形です：`run_at`を呼び、サーバーが起動できなければパニックします。`veb.run_at`は名前付きの`RunParams`を取り、Resultを返すので、ポートが塞がっている場合を自分で扱えます：

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### レスポンスの詳細

`veb.Result`は不透明なマーカーstructです：ハンドラは`ctx.res`（`http.Response`）を、たいてい`ctx.text()`などによって埋めて、それを返します。

| 呼び出し | 効果 |
|---|---|
| `ctx.text(s)` | 200、`text/plain`、本文`s` |
| `ctx.html(s)` | 200、`text/html`、本文`s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200、`application/json` |
| `ctx.file(path)` | 推測したコンテンツタイプでファイルを送る |
| `ctx.no_content()` | 本文なしの204 |
| `ctx.redirect(url, typ: .see_other)` | `url`への303（他の型：`.found`、`.moved_permanently`、`.temporary_redirect`、`.permanent_redirect`） |
| `ctx.res.set_status(.not_found)` | レスポンスのステータスを変える |
| `ctx.set_header(.content_type, 'text/csv')` | 標準ヘッダを設定 |
| `ctx.set_custom_header('X-Id', '7') or {}` | 任意のヘッダを設定 |
| `ctx.set_cookie(http.Cookie{ ... })` | `Set-Cookie`ヘッダを加える |
| `ctx.get_cookie('token') or { '' }` | リクエストからクッキーを読む |

### 並行性とサーバー

`veb.run`はブロックするので、サーバーと並行して起きるべきことはその前に - またはミドルウェアやハンドラの中で - 始める必要があります。ハンドラ自体は前の章の並行性の道具を使えます：バックグラウンドの仕事は`spawn`で始め、アプリの状態は注意して共有し、`App`はリクエスト間で共有されるが`Context`はそうでないことを覚えておいてください。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `Context`が`veb.Context`を埋め込まない | contextの型がサポートされないというコンパイルエラー | `veb.Context`を埋め込む |
| `veb.Middleware[Context]`を埋め込まずにミドルウェアを登録 | コンパイルエラー：未知のメソッド`App.use` | ミドルウェアのstructを埋め込む |
| `veb.run`なしでサーバーを開始 | プログラムはコンパイルされ、何もせず終了する | `veb.run[App, Context](mut app, port)`を呼ぶ |
| 存在しないクエリ値を`or`なしで読む | エラーではなくマップのゼロ値（`''`）が得られる | `ctx.query['q'] or { default }`を使う |
| 間違った型のパスパラメータ | 実行時に`400 Bad Request` | `string`、整数、`bool`を使う |
| `v`ブロックのファイルがサーバーを走らせると思う | ブロックが永遠に止まる | サーバーの例は`v no_run`で印す |
| 存在しないディレクトリをマウント | `mount_static_folder_at`がエラーを返す | `or`の分岐を扱う |

## リファレンス

ルートの属性：

| 属性 | 意味 |
|---|---|
| `@['/path']` | `/path`のGETルート |
| `@['/path'; post]` | POSTのみ |
| `@['/path'; get; post]` | 両方のメソッド |
| `@[get]` | メソッドだけの属性、パスは関数名から |
| `@['/users/:id']` | 引数として渡されるパスパラメータ |
| `@['/:path...']` | キャッチオールのパラメータ |

Contextのメンバー：

| メンバー | 型／用途 |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | URLパラメータの`map[string]string` |
| `ctx.form` | デコードされたフォームフィールドの`map[string]string` |
| `ctx.files` | アップロードされたファイル |
| `ctx.text/html/json/file/no_content` | レスポンスを組み立てる |
| `ctx.redirect` | リダイレクトのレスポンス |
| `ctx.ip()` | サーバーから見たクライアントのアドレス |

アプリに埋め込むstruct：

| struct | アプリに与えるもの |
|---|---|
| `veb.Middleware[Context]` | `use`、`route_use` |
| `veb.StaticHandler` | 静的ファイルの配信 |

## 演習

1. `Hello, <name>!`と答える`/hello/:name`ルートと、`Hello, stranger!`と答える`/hello`ルートを加えてください。
2. `App`のフィールドでリクエストを数えるミドルウェアを書き、その数を`X-Request-Count`ヘッダで返してください。
3. `public`フォルダを`/assets`で配信し、`index.html`を加え、`/`が`/assets/index.html`へリダイレクトするようにしてください。

## 次へ

[第16章：C相互運用](ch16-c-interop.md)
