# 第23章：ORMとデータベース

ほとんどのプログラムはいつか何かを保存します：ユーザー、注文、メモ。普通の答えはリレーショナルデータベースで、VにはV自身でクエリを書けるORM（オブジェクトリレーショナルマッピング）が同梱されています。

ORMは**アルファ状態**です：動きますが、変わることを覚悟してください。

## ORMが与えるもの

- 複数のSQLデータベースのための1つの構文 - 現在はSQLite、MySQL、Postgres。
- Vで書かれ、コンパイラにチェックされるクエリ。
- パラメータ化されたクエリ。ユーザーの入力がSQLを注入できません。
- 型付きのstructとしての結果 - 手で行をパースする必要はありません。

## 接続する

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:`は例とテストに最適です：プログラムが終わるとデータベースは消えます。実際のアプリケーションはファイルを使います。

## structはテーブル

各フィールドは列で、structの名前がテーブルの名前です：

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- 整数型の`id`という名前のフィールドは最初のフィールドでなければなりません。`@[primary; serial]`がそれを自動インクリメントの主キーにします。
- `?string`は`NULL`になりうる列になります。
- structの上の`@[table: 'customers']`はテーブルの名前を変えます（デフォルトはstructの名前で、大文字小文字を区別します）。

## 完全な例

```v
import db.sqlite

struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}

db := sqlite.connect(':memory:')!

sql db {
	create table Customer
}!

bob := Customer{
	name: 'Bob'
	nr_orders: 10
	country: 'uk'
}

sql db {
	insert bob into Customer
}!

println('inserted ${bob.name}')

sql db {
	update Customer set nr_orders = nr_orders + 1 where name == 'Bob'
}!

nr := sql db {
	select count from Customer
}!

println('customers: ${nr}')

uk := sql db {
	select from Customer where country == 'uk' && nr_orders > 0 order by id desc limit 10
}!

println('uk customers: ${uk.len}')

for c in uk {
	println('${c.id}: ${c.name}')
}

partial := sql db {
	select id, name from Customer
}!

println(partial)

sql db {
	delete from Customer where name == 'Bob'
}!

after := sql db {
	select from Customer
}!

println('after delete: ${after.len}')
```
```output
inserted Bob
customers: 1
uk customers: 1
1: Bob
[Customer{
    id: 1
    name: 'Bob'
    nr_orders: 0
    country: Option(none)
}]
after delete: 0
```

すべての`sql db { ... }`ブロックは式です。データベースのエラーを伝播するには`!`を加えてください（または`or { ... }`で扱ってください）。

## 結果を読む

- `select from Customer`は`[]Customer`を返します - ループできる型付きの配列です。
- `select count from Customer`は`int`を返します。
- `select id, name from Customer`も`[]Customer`を返します。選択しなかったフィールドはゼロ値のままです。
- optionalのフィールドは`Option(...)`で包んで表示されます - 値が設定されていれば`Option('uk')`。

## クエリのリファレンス

| 文 | 例 |
|---|---|
| テーブルを作る | `create table Customer` |
| 行を挿入 | `insert customer into Customer` |
| 更新 | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| 削除 | `delete from Customer where name == 'Bob'` |
| すべて選択 | `select from Customer` |
| 絞り込みと並べ替え | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| 数える | `select count from Customer` |
| 一部の列 | `select id, name from Customer` |

条件はVの演算子を使います：`==`、`!=`、`<`、`>`、`&&`、`||`。

## さらに深く

- ORMはブロックをコンパイル時にSQLへ翻訳します：structに存在しないフィールド名は実行時ではなくコンパイル時のエラーです。
- 古い関数呼び出しのAPI（`orm.new_query`、`QueryBuilder`）は非推奨で、2027-08-17以降に削除されます。新しいコードには`sql db { ... }`構文を使ってください。
- リファレンスとドライバのリストは`vlib/orm/`と`vlib/db/`にあります。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `insert Customer{...} into Customer` | コンパイルエラー：ORMのinsertは変数を要求する | 先にstructを変数へ代入する |
| 先頭に`id`フィールドがない | ORMが使える主キーがテーブルにない | `id int @[primary; serial]`で始める |
| `!`や`or`を忘れる | コンパイルエラー：クエリはresultを返す | `!`か`or { ... }`を加える |
| `?string`を`string`として扱う | それはoptionである | `or { '' }`で展開するかmatchする |

## 演習

1. タイトル、著者、年を持つ`Book`をモデル化し、2冊挿入して2000年以降のものを選択してください。
2. `?string`のフィールドを加え、それが`none`の行を表示してください。
3. 行を更新し、新しいselectで変更を示してください。

## 次へ

[第24章：形式検証とV](ch24-formal-verification.md)
