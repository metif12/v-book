# Reading Results and Queries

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
