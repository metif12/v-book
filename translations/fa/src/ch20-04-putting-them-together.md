# کنار هم گذاشتن

`App` صاحب دسته پایگاه داده است، پس هر مدیریت‌کننده می‌تواند از آن استفاده کند:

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

تکه‌ها را به ترتیب بخوانید:

- `db: sqlite.connect('app.db')!` فایل را باز می‌کند و اگر لازم باشد می‌سازد. در `main` یک خطا مرگبار است، پس `!` پذیرفتنی است؛ داخل یک مدیریت‌کننده نیست.
- `create table User` یک بار هنگام راه‌اندازی اجرا می‌شود؛ اجرای دوباره‌اش روی پایگاه داده موجود امن است، پس راه‌اندازی مجدد به فایل تازه نیاز ندارد. برنامه‌های واقعی اینجا قدم مهاجرت رشد می‌دهند، اما برای این پروژه همین کافی است.
- یک پارامتر مسیر به صورت آرگومان معمولی تابع می‌رسد: `:name` می‌شود `name string`.
- `ctx.form['name']` فیلد بدنه POST را می‌خواند. مقدار خالی از `ctx.request_error` پاسخ 400 می‌گیرد، نه یک سطر پایگاه داده.
- `ctx.redirect('/users', typ: .see_other)` با 303 پاسخ می‌دهد، تا مرورگر POST را به GET فهرست تبدیل کند.

با سرور در حال اجرا، مسیرها این‌طور پاسخ می‌دهند:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```
