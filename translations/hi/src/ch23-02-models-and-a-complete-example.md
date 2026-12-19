# Models and a Complete Example

हर फ़ील्ड एक कॉलम है, और struct का नाम टेबल का नाम है:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- इंटीजर टाइप की `id` नामक फ़ील्ड पहली होनी चाहिए; `@[primary; serial]`
  उसे ऑटो-इंक्रीमेंटिंग प्राइमरी की बनाता है।
- `?string` एक ऐसा कॉलम बनता है जो `NULL` हो सकता है।
- struct के ऊपर `@[table: 'customers']` टेबल का नाम बदल देता है (डिफ़ॉल्ट
  struct का नाम है, केस-संवेदी)।

## एक पूरा उदाहरण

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

हर `sql db { ... }` ब्लॉक एक एक्सप्रेशन है। डेटाबेस एरर फैलाने के लिए `!` जोड़ें (या उसे
`or { ... }` से संभालें)।
