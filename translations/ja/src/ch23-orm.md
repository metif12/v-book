# 第23章：ORMとデータベース

ほとんどのプログラムはいつか何かを保存します：ユーザー、注文、メモ。普通の答えはリレーショナルデータベースで、VにはV自身でクエリを書けるORM（オブジェクトリレーショナルマッピング）が同梱されています。

ORMは**アルファ状態**です：動きますが、変わることを覚悟してください。

## In this chapter

- [Getting Started](ch23-01-getting-started.md)
- [Models and a Complete Example](ch23-02-models-and-a-complete-example.md)
- [Reading Results and Queries](ch23-03-reading-results-and-queries.md)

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
