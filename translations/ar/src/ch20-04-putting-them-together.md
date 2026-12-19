# Putting Them Together

`App` يملك مقبض قاعدة البيانات، فيستطيع كل معالج استخدامه:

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

اقرأ القطع بالترتيب:

- `db: sqlite.connect('app.db')!` يفتح الملف، وينشئه إن لزم. في
  `main` يكون الخطأ قاتلاً، فـ `!` مقبول؛ أما داخل معالج فليس كذلك.
- `create table User` يعمل مرة عند البدء؛ تشغيله مجدداً على قاعدة
  بيانات موجودة آمن، فإعادة التشغيل لا تحتاج ملفاً جديداً. التطبيقات الحقيقية تنمو
  خطوة هجرة هنا، لكن هذا يكفي للمشروع.
- معامل المسار يصل كوسيط دالة عادي: `:name` يصبح
  `name string`.
- `ctx.form['name']` يقرأ حقل جسم POST. القيمة الفارغة تحصل على استجابة 400
  من `ctx.request_error` بدلاً من صف في قاعدة البيانات.
- `ctx.redirect('/users', typ: .see_other)` يجيب بـ 303، فيحوّل
  المتصفح POST إلى GET للقائمة.

مع تشغيل الخادم، تجيب المسارات هكذا:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```
