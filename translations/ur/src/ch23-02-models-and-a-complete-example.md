# Models and a Complete Example

ہر فیلڈ ایک کالم ہے، اور struct کا نام جدول کا نام:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- انٹیجر ٹائپ کی `id` نامی فیلڈ پہلی ہونی چاہیے؛ `@[primary; serial]`
  اسے خود بڑھنے والی پرائمری کلید بناتا ہے۔
- `?string` ایسا کالم بنتا ہے جو `NULL` ہو سکتا ہے۔
- struct کے اوپر `@[table: 'customers']` جدول کا نام بدل دیتا ہے (ڈیفالٹ
  struct کا نام ہے، حروف کے فرق کے ساتھ)۔

## ایک مکمل مثال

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

ہر `sql db { ... }` بلاک ایک اظہار ہے۔ ڈیٹا بیس کی خرابی آگے بھیجنے کے لیے `!` لگائیں (یا اسے `or { ... }` سے سنبھالیں)۔
