# অধ্যায় 23: ORM এবং ডেটাবেস

বেশিরভাগ প্রোগ্রাম একসময় কিছু সংরক্ষণ করে: একজন user, একটি order, একটি note। স্বাভাবিক উত্তর রিলেশনাল ডেটাবেস, আর V-এর সাথে একটি ORM (object-relational mapping) আসে যা দিয়ে V-তেই query লেখা যায়।

ORM **alpha অবস্থায়** আছে: এটি কাজ করে, কিন্তু বদলাবে বলে ধরে নিন।

## ORM যা দেয়

- কয়েকটি SQL ডেটাবেসের জন্য এক সিনট্যাক্স - আজ SQLite, MySQL আর Postgres।
- V-তে লেখা query, কম্পাইলার যাচাই করে।
- Parameterised query, তাই ব্যবহারকারীর ইনপুট SQL ইনজেক্ট করতে পারে না।
- Typed struct হিসেবে ফলাফল - হাতে row parse করতে হয় না।

## সংযোগ

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` উদাহরণ আর টেস্টের জন্য আদর্শ: প্রোগ্রাম শেষ হলে ডেটাবেস মিলিয়ে যায়। আসল অ্যাপ্লিকেশন ফাইল ব্যবহার করে।

## struct-ই টেবিল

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

## ফলাফল পড়া

- `select from Customer` ফেরত দেয় `[]Customer` - typed অ্যারে যা লুপ করতে পারেন।
- `select count from Customer` ফেরত দেয় `int`।
- `select id, name from Customer` তবুও `[]Customer` ফেরত দেয়; যে ফিল্ড select করেননি সেগুলো তাদের শূন্য মান ধরে রাখে।
- ঐচ্ছিক ফিল্ড `Option(...)`-এ মোড়া অবস্থায় প্রিন্ট হয় - সেট মানের জন্য `Option('uk')`।

## Query রেফারেন্স

| স্টেটমেন্ট | উদাহরণ |
|---|---|
| টেবিল তৈরি | `create table Customer` |
| সারি ঢোকানো | `insert customer into Customer` |
| আপডেট | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| ডিলিট | `delete from Customer where name == 'Bob'` |
| সব select | `select from Customer` |
| ফিল্টার ও সাজানো | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| গণনা | `select count from Customer` |
| কিছু কলাম | `select id, name from Customer` |

শর্তে V অপারেটর ব্যবহার হয়: `==`, `!=`, `<`, `>`, `&&`, `||`।

## আরও গভীরে

- ORM কম্পাইল টাইমে আপনার ব্লক SQL-এ অনুবাদ করে: struct-এ না থাকা ফিল্ডের নাম রানটাইম নয়, কম্পাইল এরর।
- পুরনো ফাংশন-কল API (`orm.new_query`, `QueryBuilder`) ডিপ্রিকেটেড এবং 2027-08-17-এর পরে সরানো হবে; নতুন কোডে `sql db { ... }` সিনট্যাক্স ব্যবহার করুন।
- রেফারেন্স আর ড্রাইভারের তালিকা আছে `vlib/orm/` আর `vlib/db/`-এ।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `insert Customer{...} into Customer` | কম্পাইল এরর: ORM insert requires a variable | আগে struct একটি ভেরিয়েবলে অ্যাসাইন করুন |
| প্রথমে `id` ফিল্ড না থাকা | ORM যে primary key ব্যবহার করতে পারে তা টেবিলে নেই | `id int @[primary; serial]` দিয়ে শুরু করুন |
| `!` বা `or` ভোলা | কম্পাইল এরর: the query returns a result | `!` বা `or { ... }` যোগ করুন |
| `?string`-কে `string` ভাবা | এটি option | `or { '' }` দিয়ে বা match দিয়ে খুলুন |

## অনুশীলনী

1. title, author আর year সহ `Book` মডেল করুন, দুটি ঢুকিয়ে 2000-এর পরেরগুলো select করুন।
2. একটি `?string` ফিল্ড যোগ করুন আর যেসব সারিতে তা `none` সেগুলো প্রিন্ট করুন।
3. একটি সারি আপডেট করে নতুন select দিয়ে পরিবর্তনটি দেখান।

## পরবর্তী

[অধ্যায় 24: ফরমাল ভেরিফিকেশন এবং V](ch24-formal-verification.md)
