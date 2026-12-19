# Putting Them Together

`App` ڈیٹا بیس ہینڈل کا مالک ہے، اس لیے ہر ہینڈلر اسے استعمال کر سکتا ہے:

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

ٹکڑوں کو ترتیب سے پڑھیں:

- `db: sqlite.connect('app.db')!` فائل کھولتا ہے، ضرورت ہو تو بنا دیتا ہے۔
  `main` میں خرابی مہلک ہے، اس لیے `!` قابلِ قبول ہے؛ ہینڈلر کے اندر نہیں۔
- `create table User` اسٹارٹ اپ پر ایک بار چلتا ہے؛ موجودہ
  ڈیٹا بیس پر دوبارہ چلانا محفوظ ہے، اس لیے ری اسٹارٹ کو نئی فائل کی ضرورت نہیں۔ حقیقی ایپس یہاں مائگریشن کا قدم بڑھاتی ہیں، لیکن اس پروجیکٹ کے لیے یہ کافی ہے۔
- پاتھ پیرامیٹر عام فنکشن دلیل کے طور پر آتا ہے: `:name` بن جاتا ہے
  `name string`۔
- `ctx.form['name']` POST باڈی فیلڈ پڑھتا ہے۔ خالی قدر کو `ctx.request_error` سے 400 جواب ملتا ہے، ڈیٹا بیس قطار کے بجائے۔
- `ctx.redirect('/users', typ: .see_other)` 303 کے ساتھ جواب دیتا ہے، اس لیے
  براؤزر POST کو فہرست کی GET میں بدل دیتا ہے۔

سرور چلتے ہوئے روٹس ایسے جواب دیتے ہیں:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```
