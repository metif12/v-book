# Putting Them Together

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
