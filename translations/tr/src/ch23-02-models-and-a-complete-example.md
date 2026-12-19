# Models and a Complete Example

Her alan bir sütundur ve struct adı tablo adıdır:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- Tamsayı tipli `id` adlı bir alan ilk alan olmalıdır; `@[primary; serial]`
  onu otomatik artan birincil anahtar yapar.
- `?string`, `NULL` olabilecek bir sütuna dönüşür.
- Struct'ın üstündeki `@[table: 'customers']` tabloyu yeniden adlandırır
  (varsayılan struct adıdır, büyük/küçük harfe duyarlı).

## Tam bir örnek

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

Her `sql db { ... }` bloğu bir ifadedir. Bir veritabanı hatasını yaymak için `!` ekleyin (ya da `or { ... }` ile ele alın).
