# Reading Results and Queries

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
