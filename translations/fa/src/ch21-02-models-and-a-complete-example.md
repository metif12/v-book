# مدل‌ها و یک مثال کامل

هر فیلد یک ستون است و نام struct نام جدول:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- فیلدی به نام `id` از نوع عدد صحیح باید اولین فیلد باشد؛ `@[primary; serial]`
  آن را کلید اصلی خودافزا می‌کند.
- `?string` به ستونی تبدیل می‌شود که می‌تواند `NULL` باشد.
- `@[table: 'customers']` بالای struct نام جدول را عوض می‌کند (پیش‌فرض
  نام struct است، حساس به حروف بزرگ و کوچک).

## یک مثال کامل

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

هر بلوک `sql db { ... }` یک عبارت است. برای انتشار خطای پایگاه داده `!` اضافه کنید (یا با `or { ... }` مدیریتش کنید).
