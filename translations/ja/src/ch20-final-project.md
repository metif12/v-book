# 第20章：最終プロジェクト：Webアプリケーション

この章では小さなWebアプリケーションを端から端まで作ります：SQLiteに裏付けられた、[Veb](ch15-veb-web-framework.md)が配信するユーザーディレクトリです。ルーティング、JSON、フォーム、データベース、エラー処理が1つのプログラムで出会うプロジェクトであり、本の残りで身につけた習慣が結果の心地よさを決めるプロジェクトでもあります。

アプリには4つのルートがあります：

- `GET /` - ウェルカムページ
- `GET /hello/:name` - パスパラメータ
- `GET /users` - ユーザーリストをJSONで
- `POST /users` - フォームのフィールドからユーザーを作成

データベースは単一のファイル`app.db`で、初回起動時に作られます。

## In this chapter

- [Project Setup](ch20-01-project-setup.md)
- [The Database Layer](ch20-02-the-database-layer.md)
- [The Web Layer](ch20-03-the-web-layer.md)
- [Putting Them Together](ch20-04-putting-them-together.md)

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
