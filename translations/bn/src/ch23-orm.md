# অধ্যায় 23: ORM এবং ডেটাবেস

বেশিরভাগ প্রোগ্রাম একসময় কিছু সংরক্ষণ করে: একজন user, একটি order, একটি note। স্বাভাবিক উত্তর রিলেশনাল ডেটাবেস, আর V-এর সাথে একটি ORM (object-relational mapping) আসে যা দিয়ে V-তেই query লেখা যায়।

ORM **alpha অবস্থায়** আছে: এটি কাজ করে, কিন্তু বদলাবে বলে ধরে নিন।

## In this chapter

- [Getting Started](ch23-01-getting-started.md)
- [Models and a Complete Example](ch23-02-models-and-a-complete-example.md)
- [Reading Results and Queries](ch23-03-reading-results-and-queries.md)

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
