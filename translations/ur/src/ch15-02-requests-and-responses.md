# Requests and Responses

ایٹریبیوٹ ایک یا زیادہ میتھڈز کے نام لے سکتا ہے۔ میتھڈ ایٹریبیوٹ کے بغیر روٹ
صرف `GET` درخواستوں کا جواب دیتا ہے:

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

`POST`، `PUT` اور `PATCH` کے لیے، ڈی کوڈ شدہ فارم فیلڈز `ctx.form` میں ہیں اور اپ لوڈ شدہ
فائلیں `ctx.files` میں۔ خام درخواست `ctx.req` پر ہے، اس لیے `ctx.req.method`،
`ctx.req.url` اور `ctx.req.header` ہمیشہ دستیاب ہیں۔

## JSON جوابات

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

`ctx.json(value)` کسی V قدر کو JSON میں اینکوڈ کرتا ہے اور
`Content-Type: application/json` سیٹ کرتا ہے۔ اوپر والے روٹ کا جواب مختصر ہے:
`[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`۔ `ctx.json_pretty` انڈینٹ شدہ
شکل ہے۔
