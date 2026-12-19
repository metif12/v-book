# Models and a Complete Example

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
