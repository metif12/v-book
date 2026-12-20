# درخواست‌ها و پاسخ‌ها

یک ویژگی می‌تواند یک یا چند متد را نام ببرد. مسیری بدون ویژگی متد فقط به درخواست‌های `GET` پاسخ می‌دهد:

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/login'; get; post]
fn (app App) login(mut ctx Context) veb.Result {
	if ctx.req.method == .get {
		return ctx.html('<form method="post"><input name="user"></form>')
	}
	user := ctx.form['user'] or { 'anonymous' }
	return ctx.redirect('/welcome?user=${user}', typ: .see_other)
}

@['/welcome']
fn (app App) welcome(mut ctx Context) veb.Result {
	ctx.res.set_status(.accepted)
	return ctx.text('welcome')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

برای `POST`، `PUT` و `PATCH`، فیلدهای فرم رمزگشایی‌شده در `ctx.form` و فایل‌های آپلودشده در `ctx.files` هستند. درخواست خام روی `ctx.req` است، بنابراین `ctx.req.method`، `ctx.req.url` و `ctx.req.header` همیشه در دسترس‌اند.

## پاسخ‌های JSON

```v no_run
import veb

struct User {
	id   int
	name string
}

struct App {}

struct Context {
	veb.Context
}

@['/api/users']
fn (app App) users(mut ctx Context) veb.Result {
	users := [
		User{id: 1, name: 'Alice'},
		User{id: 2, name: 'Bob'},
	]
	return ctx.json(users)
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`ctx.json(value)` یک مقدار V را به JSON تبدیل می‌کند و `Content-Type: application/json` را تنظیم می‌کند. پاسخ مسیر بالا فشرده است: `[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty` نسخه تورفته است.
