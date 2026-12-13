# অধ্যায় 20: ফাইনাল প্রজেক্ট: ওয়েব অ্যাপ্লিকেশন

এই অধ্যায়ে একটি ছোট ওয়েব অ্যাপ্লিকেশন শুরু থেকে শেষ পর্যন্ত বানানো হবে: [Veb](ch15-veb-web-framework.md) দিয়ে সার্ভ করা একটি user ডিরেক্টরি, SQLite-ভিত্তিক। এটিই সেই প্রজেক্ট যেখানে রাউটিং, JSON, ফর্ম, ডেটাবেস আর এরর হ্যান্ডলিং এক প্রোগ্রামে মেলে - আর যেখানে বইয়ের বাকি অংশের অভ্যাস ফলাফল কত সুখকর হবে তা ঠিক করে।

অ্যাপে চারটি রাউট:

- `GET /` - একটি স্বাগত পৃষ্ঠা
- `GET /hello/:name` - একটি পাথ প্যারামিটার
- `GET /users` - user তালিকা JSON হিসেবে
- `POST /users` - ফর্ম ফিল্ড থেকে user তৈরি

ডেটাবেস একক ফাইল, `app.db`, প্রথম রানে তৈরি হয়।

## প্রজেক্ট সেটআপ

```bash
mkdir myapp
cd myapp
v init
```

`veb` আর `db.sqlite` দুটোই V-এর সাথে আসে, তাই ইনস্টল করার কিছু নেই। তৈরি হওয়া `v.mod` রাখুন আর `main.v` বদলান।

## ডেটাবেস স্তর

V ORM struct-কে টেবিলে বদলায়। `@[primary; sql: serial]` `id`-কে স্বয়ংক্রিয়ভাবে বাড়া primary key বানায়:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

সম্পূর্ণ প্রোগ্রাম যা টেবিল তৈরি, insert, select, update আর delete করে - `:memory:` এটিকে ফাইলসিস্টেমের বাইরে রাখে:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

fn main() {
	mut db := sqlite.connect(':memory:')!
	sql db {
		create table User
	}!
	alice := User{ name: 'Alice', email: 'alice@example.com' }
	bob := User{ name: 'Bob', email: 'bob@example.com' }
	sql db {
		insert alice into User
	}!
	sql db {
		insert bob into User
	}!

	for u in sql db {
		select from User
	}! {
		println('${u.id} ${u.name} ${u.email}')
	}

	sql db {
		update User set name = 'Alicia' where id == 1
	}!
	one := sql db {
		select from User where id == 1
	}!
	println(one[0].name)

	sql db {
		delete from User where id == 2
	}!
	println(db.q_int('select count(*) from User')!)
}
```
```output
1 Alice alice@example.com
2 Bob bob@example.com
Alicia
1
```

মনে গেঁথে নেওয়ার তিনটি নিয়ম:

- `sql db { ... }` এক্সপ্রেশন একটি result দেয়; `!` এরর প্রোপাগেট করে,
  `or { ... }` তা সামলায়।
- `insert` ভেরিয়েবল নেয়, struct লিটারাল নয়। আগে অ্যাসাইন করুন।
- ORM যথেষ্ট না হলে `db.q_int('select ...')` কাঁচা SQL-এর এস্কেপ হ্যাচে পৌঁছায়। এটিও result দেয়।

## ওয়েব স্তর

Veb আছে [অধ্যায় 15](ch15-veb-web-framework.md)-এ; সংক্ষেপে `veb.Context` এমবেড করা `Context` struct, ভাগ করা অবস্থা ধরে রাখা `App` struct, আর রাউট attribute সহ মেথড:

```v no_run
import veb

struct Context {
	veb.Context
}

struct App {}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`veb.run` সার্ভার শুরু করে আর কখনো ফেরত আসে না, এজন্যই এই ব্লকগুলো `v no_run` চিহ্নিত: `v -check` তবুও কম্পাইল করে, কিন্তু চালালে চিরকাল ব্লক করত।

context আর্গুমেন্ট `mut` হতে হবে - রেসপন্স মেথডগুলো এর মধ্য দিয়ে লেখে - আর হ্যান্ডলার `veb.Result` ফেরত দেয়, যা `ctx.text`, `ctx.json` আর বন্ধুরা উৎপন্ন করে।

## একসাথে জোড়া লাগানো

`App` ডেটাবেস হ্যান্ডেলের মালিক, তাই প্রতিটি হ্যান্ডলার তা ব্যবহার করতে পারে:

```v no_run
import veb
import db.sqlite

pub struct Context {
	veb.Context
}

pub struct App {
mut:
	db sqlite.DB
}

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

@['/hello/:name']
fn (mut app App) hello(mut ctx Context, name string) veb.Result {
	return ctx.text('Hello, ${name}!')
}

@['/users']
fn (mut app App) users(mut ctx Context) veb.Result {
	users := sql app.db {
		select from User
	} or { []User{} }
	return ctx.json(users)
}

@['/users'; post]
fn (mut app App) create_user(mut ctx Context) veb.Result {
	name := ctx.form['name']
	if name == '' {
		return ctx.request_error('name is required')
	}
	user := User{ name: name }
	sql app.db {
		insert user into User
	} or { return ctx.server_error(err.msg()) }
	return ctx.redirect('/users', typ: .see_other)
}

fn main() {
	mut app := &App{
		db: sqlite.connect('app.db')!
	}
	sql app.db {
		create table User
	} or { panic(err) }
	veb.run[App, Context](mut app, 8080)
}
```

টুকরোগুলো ক্রমে পড়ুন:

- `db: sqlite.connect('app.db')!` ফাইলটি খোলে, দরকার হলে তৈরি করে। `main`-এ
  এরর মারাত্মক, তাই `!` গ্রহণযোগ্য; হ্যান্ডলারের ভিতরে নয়।
- `create table User` শুরুর সময় একবার চলে; বিদ্যমান ডেটাবেসে আবার চালানো
  নিরাপদ, তাই রিস্টার্টে নতুন ফাইল লাগে না। আসল অ্যাপে এখানে migration ধাপ বাড়ে,
  কিন্তু প্রজেক্টের জন্য এটিই যথেষ্ট।
- পাথ প্যারামিটার সাধারণ ফাংশন আর্গুমেন্ট হিসেবে আসে: `:name` হয় `name string`।
- `ctx.form['name']` POST বডির ফিল্ড পড়ে। খালি মান ডেটাবেস সারির বদলে
  `ctx.request_error` থেকে 400 রেসপন্স পায়।
- `ctx.redirect('/users', typ: .see_other)` 303 দিয়ে উত্তর দেয়, তাই ব্রাউজার
  POST-কে তালিকার GET-এ বদলে দেয়।

সার্ভার চলা অবস্থায় রাউটগুলো এভাবে উত্তর দেয়:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```

## আরও গভীরে

**JSON-ই struct।** `ctx.json(users)` `[]User` slice ফিল্ডের নাম কী হিসেবে সিরিয়ালাইজ করে, তাই API-র জন্য গড়া struct-ই API ডকুমেন্টেশন।

**Query string একটি ম্যাপ।** `ctx.query` URL প্যারামিটার ধরে -
`/search?q=v` দেয় `ctx.query['q'] == 'v'` - আর `ctx.form` রিকোয়েস্ট বডি ধরে। GET-এ `form`-এর দিকে যাবেন না।

**এররই রেসপন্স।** `ctx.request_error(msg)` 400 পাঠায়, `ctx.server_error(msg)` 500, আর দুটোই `veb.Result` ফেরত দেয় যাতে হ্যান্ডলার সেগুলো `return` করতে পারে। `ctx.text` ফেরত দেওয়া হ্যান্ডলার ডিফল্টে 200 উত্তর দেয়।

**এক সংযোগ, অনেক রিকোয়েস্ট।** `App` প্রতিটি রিকোয়েস্টে ভাগ হয়, আর `sqlite.DB` একটি হ্যান্ডেল। প্রতি রিকোয়েস্টে না করে `main`-এ একবার খুলুন, আর লেখা ছোট রাখুন - SQLite একবারে একজন লেখককে অনুমতি দেয়।

**কাঁচা SQL ধারালো হাতিয়ার।** ORM মান parameterize করে। ব্যবহারকারীর ইনপুট দিয়ে query-র স্ট্রিং গড়া - `db.exec("select * from User where name = '${name}'")` - এভাবেই SQL injection ঘটে; ব্যবহারকারীর ডেটা SQL টেক্সটের বাইরে রাখুন।

**HTML আর ফাইল সার্ভ করা।** `ctx.html('<h1>Users</h1>')` সরাসরি HTML পাঠায়। আসল পৃষ্ঠার জন্য Veb `$tmpl` দিয়ে V টেমপ্লেট সমর্থন করে, আলোচনা আছে অধ্যায় 15-এ। CSS আর ছবির ডিরেক্টরি `app.mount_static_folder_at(dir, '/assets')` দিয়ে মাউন্ট করা যায়।

**এটি ডেপ্লয় করা।** V ওয়েব সার্ভার একটি বাইনারি। `-prod` দিয়ে বিল্ড করুন, `app.db` স্থায়ী ভলিউমে রাখুন, আর কন্টেইনার ও ক্রস বিল্ডের জন্য [অধ্যায় 21](ch21-cross-compilation-and-deployment.md) পড়ুন।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | কম্পাইল এরর: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | কম্পাইল এরর: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` তারপর `insert u into User` |
| `sqlite` result উপেক্ষা | কম্পাইল এরর: কল result দেয় আর তা সামলাতে হবে | `!` বা `or { ... }` যোগ করুন |
| `create table` ভোলা | V প্যানিক: `no such table: user` | শুরুর সময় স্কিমা তৈরি করুন |
| GET-এ `ctx.form` পড়া | কোনো ফর্ম ডেটা সেট নেই | URL-এর জন্য `ctx.query` ব্যবহার করুন |
| প্রতি রিকোয়েস্টে DB খোলা | প্রতি রিকোয়েস্টে সংযোগ, ভাগ করা অবস্থা নেই | `App`-এ একটি `sqlite.DB` |
| ব্যবহারকারীর ইনপুট দিয়ে SQL গড়া | SQL injection | ORM, বা parameter ব্যবহার করুন |

## রেফারেন্স

| টুকরো | রূপ |
|---|---|
| রাউট | মেথডের উপরে `@['/path']` |
| মেথডসহ রাউট | `@['/path'; post]` |
| পাথ প্যারামিটার | `@['/users/:id']`, হ্যান্ডলার আর্গুমেন্ট `id string` |
| App | `veb.run[App, Context](mut app, port)` |
| টেক্সট / HTML / JSON | `ctx.text(s)`, `ctx.html(s)`, `ctx.json(v)` |
| এরর | `ctx.request_error(msg)`, `ctx.server_error(msg)` |
| রিডাইরেক্ট | `ctx.redirect(url, typ: .see_other)` |
| ফর্ম / query | `ctx.form['name']`, `ctx.query['q']` |
| টেবিল | `struct User { id int @[primary; sql: serial] ... }` |
| SQL ব্লক | `sql db { select from User where id == 1 }!` |
| কাঁচা SQL | `db.exec(sql)!`, `db.q_int(sql)!` |

## অনুশীলনী

1. `GET /users/:id` যোগ করুন যা এক user JSON হিসেবে ফেরত দেয়, আর id না
   থাকলে 404।
2. create রাউটে একটি `email` ফর্ম ফিল্ড যোগ করুন, আর `@` ছাড়া ঠিকানা
   `ctx.request_error` দিয়ে প্রত্যাখ্যান করুন।
3. `ctx.html` দিয়ে user তালিকা HTML টেবিল হিসেবে রেন্ডার করুন, আর পৃষ্ঠা থেকে
   JSON endpoint-এ লিংক দিন।

এখন আপনি একটি আসল full-stack V প্রোগ্রাম বানিয়েছেন: টাইপযুক্ত ডেটাবেস স্তর,
একটি ওয়েব সার্ভার, আর একটি API। পরের দুই অধ্যায় এটিকে বাকি পথ নিয়ে যায় -
অন্য মেশিনের জন্য বাইনারি বানানো, আর তাদের দ্রুত করা।
