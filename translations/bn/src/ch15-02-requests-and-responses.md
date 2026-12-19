# Requests and Responses

একটি attribute এক বা একাধিক মেথডের নাম দিতে পারে। মেথড attribute ছাড়া রাউট শুধু `GET` রিকোয়েস্টের উত্তর দেয়:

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

`POST`, `PUT` আর `PATCH`-এর জন্য ডিকোড করা ফর্ম ফিল্ড `ctx.form`-এ আর আপলোড করা ফাইল `ctx.files`-এ। কাঁচা রিকোয়েস্ট `ctx.req`-তে, তাই `ctx.req.method`, `ctx.req.url` আর `ctx.req.header` সবসময় পাওয়া যায়।

## JSON রেসপন্স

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

`ctx.json(value)` একটি V মান JSON হিসেবে এনকোড করে আর `Content-Type: application/json` সেট করে। উপরের রাউটের রেসপন্স সংক্ষিপ্ত: `[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`। `ctx.json_pretty` ইনডেন্টেড রূপ।
