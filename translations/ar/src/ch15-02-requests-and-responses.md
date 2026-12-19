# Requests and Responses

يمكن للسمة أن تسمّي دالة واحدة أو أكثر. المسار بلا سمة دالة
يجيب طلبات `GET` فقط:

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

بالنسبة لـ `POST` و `PUT` و `PATCH`، تكون حقول النموذج المفكوكة في `ctx.form` والملفات
المرفوعة في `ctx.files`. الطلب الخام في `ctx.req`، فـ `ctx.req.method` و
`ctx.req.url` و `ctx.req.header` متاحة دائماً.

## استجابات JSON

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

`ctx.json(value)` يرمّز قيمة V كـ JSON ويضبط
`Content-Type: application/json`. استجابة المسار أعلاه مضغوطة:
`[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. و`ctx.json_pretty` هي
الصيغة المزاحة.
