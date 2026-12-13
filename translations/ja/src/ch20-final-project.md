# 第20章：最終プロジェクト：Webアプリケーション

この章では小さなWebアプリケーションを端から端まで作ります：SQLiteに裏付けられた、[Veb](ch15-veb-web-framework.md)が配信するユーザーディレクトリです。ルーティング、JSON、フォーム、データベース、エラー処理が1つのプログラムで出会うプロジェクトであり、本の残りで身につけた習慣が結果の心地よさを決めるプロジェクトでもあります。

アプリには4つのルートがあります：

- `GET /` - ウェルカムページ
- `GET /hello/:name` - パスパラメータ
- `GET /users` - ユーザーリストをJSONで
- `POST /users` - フォームのフィールドからユーザーを作成

データベースは単一のファイル`app.db`で、初回起動時に作られます。

## プロジェクトのセットアップ

```bash
mkdir myapp
cd myapp
v init
```

`veb`も`db.sqlite`もVに同梱されているので、インストールするものはありません。生成された`v.mod`を保ち、`main.v`を置き換えてください。

## データベース層

VのORMはstructをテーブルに変えます。`@[primary; sql: serial]`は`id`を自動インクリメントの主キーにします：

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

テーブルを作り、挿入し、選択し、更新し、削除する完全なプログラムです - `:memory:`はそれをファイルシステムの外に保ちます：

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

焼き付けておくべき3つのルール：

- `sql db { ... }`の式はresultを返します。`!`はエラーを伝播し、`or { ... }`はそれを扱います。
- `insert`はstructリテラルではなく変数を取ります。先に代入してください。
- `db.q_int('select ...')`はORMで足りないときの生SQLの抜け道です。これもresultを返します。

## Web層

Vebは[第15章](ch15-veb-web-framework.md)で扱っています。短く言えば、`veb.Context`を埋め込む`Context` struct、共有状態を持つ`App` struct、そしてルート属性で注釈したメソッドです：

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

`veb.run`はサーバーを開始して決して戻らないので、これらのブロックは`v no_run`で印されています：`v -check`はまだコンパイルしますが、実行すると永遠にブロックします。

contextの引数は`mut`でなければなりません - レスポンスのメソッドはそれを通して書きます - そしてハンドラは`veb.Result`を返します。`ctx.text`、`ctx.json`などが生成するのがそれです。

## 組み合わせる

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

## さらに深く

**JSONはstruct。** `ctx.json(users)`は`[]User`のスライスをフィールド名をキーとしてシリアライズするので、APIの形に作られたstructがAPIのドキュメントになります。

**クエリ文字列はマップ。** `ctx.query`はURLのパラメータを保持し - `/search?q=v`は`ctx.query['q'] == 'v'` - `ctx.form`はリクエストの本文を保持します。GETで`form`に手を伸ばさないでください。

**エラーはレスポンス。** `ctx.request_error(msg)`は400を、`ctx.server_error(msg)`は500を送り、どちらも`veb.Result`を返すのでハンドラはそれらを`return`できます。`ctx.text`を返すハンドラはデフォルトで200に答えます。

**1つの接続、多くのリクエスト。** `App`はすべてのリクエストに共有され、`sqlite.DB`はハンドルです。リクエストごとではなく`main`で一度開き、書き込みは短く保ってください - SQLiteは一度に1つの書き手を許します。

**生SQLは鋭い道具。** ORMは値をパラメータ化します。ユーザーの入力を文字列連結してクエリを作る - `db.exec("select * from User where name = '${name}'")` - のがSQLインジェクションの起きる原因です。ユーザーのデータをSQLのテキストに入れないでください。

**HTMLとファイルを配信する。** `ctx.html('<h1>Users</h1>')`はHTMLを直接送ります。本物のページには、Vebは`$tmpl`によるVのテンプレートをサポートし、第15章で扱っています。CSSと画像のディレクトリは`app.mount_static_folder_at(dir, '/assets')`でマウントできます。

**デプロイする。** VのWebサーバーは単一のバイナリです。`-prod`でビルドし、`app.db`を永続ボリュームに置き、コンテナとクロスビルドについては[第21章](ch21-cross-compilation-and-deployment.md)を読んでください。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | コンパイルエラー：`veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | コンパイルエラー：`ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}`としてから`insert u into User` |
| `sqlite`のresultを無視 | コンパイルエラー：呼び出しはresultを返し、扱わなければならない | `!`か`or { ... }`を加える |
| `create table`を忘れる | Vのパニック：`no such table: user` | 起動時にスキーマを作る |
| GETで`ctx.form`を読む | フォームのデータは設定されない | URLには`ctx.query`を使う |
| リクエストごとにDBを開く | リクエストごとの接続で、共有状態がない | `App`に1つの`sqlite.DB` |
| ユーザーの入力でSQLを組み立てる | SQLインジェクション | ORMかパラメータを使う |

## リファレンス

| 部品 | 形 |
|---|---|
| ルート | メソッドの上の`@['/path']` |
| メソッド付きルート | `@['/path'; post]` |
| パスパラメータ | `@['/users/:id']`、ハンドラの引数`id string` |
| アプリ | `veb.run[App, Context](mut app, port)` |
| テキスト／HTML／JSON | `ctx.text(s)`、`ctx.html(s)`、`ctx.json(v)` |
| エラー | `ctx.request_error(msg)`、`ctx.server_error(msg)` |
| リダイレクト | `ctx.redirect(url, typ: .see_other)` |
| フォーム／クエリ | `ctx.form['name']`、`ctx.query['q']` |
| テーブル | `struct User { id int @[primary; sql: serial] ... }` |
| SQLブロック | `sql db { select from User where id == 1 }!` |
| 生SQL | `db.exec(sql)!`、`db.q_int(sql)!` |

## 演習

1. 1人のユーザーをJSONで返し、idが存在しなければ404を返す`GET /users/:id`を加えてください。
2. 作成のルートに`email`のフォームフィールドを加え、`@`のないアドレスを`ctx.request_error`で拒否してください。
3. `ctx.html`でユーザーリストをHTMLの表としてレンダリングし、そのページからJSONのエンドポイントにリンクしてください。

これで本物のフルスタックのVプログラムを作りました：型付きのデータベース層、Webサーバー、API。残りを次の2つの章が仕上げます - 他のマシン向けのバイナリのビルドと、それを速くすること。
