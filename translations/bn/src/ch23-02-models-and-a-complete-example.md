# Models and a Complete Example

প্রতিটি ফিল্ড একটি কলাম, আর struct-এর নামই টেবিলের নাম:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- ইন্টিজার টাইপের `id` নামের ফিল্ড প্রথমে থাকতে হবে; `@[primary; serial]`
  এটিকে স্বয়ংক্রিয়ভাবে বাড়া primary key বানায়।
- `?string` এমন কলাম হয় যা `NULL` হতে পারে।
- struct-এর উপরে `@[table: 'customers']` টেবিলের নাম বদলায় (ডিফল্ট struct-এর
  নাম, কেস-সংবেদনশীল)।

## একটি সম্পূর্ণ উদাহরণ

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

প্রতিটি `sql db { ... }` ব্লক একটি এক্সপ্রেশন। ডেটাবেস এরর প্রোপাগেট করতে `!` যোগ করুন (বা `or { ... }` দিয়ে সামলান)।
