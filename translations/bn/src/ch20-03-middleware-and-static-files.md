# মিডলওয়্যার ও স্ট্যাটিক ফাইল

মিডলওয়্যার প্রতিটি রাউটের চারপাশে চলে (বা বাছাই করা রাউটের চারপাশে)। অ্যাপে `veb.Middleware[Context]` এমবেড করুন, এমন ফাংশন লিখুন যা আপনার context নেয় আর `bool` ফেরত দেয়, তারপর তা রেজিস্টার করুন:

```v no_run
import veb

struct App {
	veb.Middleware[Context]
}

struct Context {
	veb.Context
}

fn log_request(mut ctx Context) bool {
	println('${ctx.req.method} ${ctx.req.url}')
	return true
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Hello, veb!')
}

fn main() {
	mut app := &App{}
	app.use(handler: log_request)
	veb.run[App, Context](mut app, 8080)
}
```

রাউটে যেতে `true` ফেরত দিন, মিডলওয়্যার নিজের রেসপন্স পাঠানোর পরে থামতে `false`। `app.use(handler: ..., after: true)` রাউটের আগের বদলে পরে ফাংশন চালায়; `app.route_use('/admin', handler: ...)` তা একটি রাউটে সীমিত করে। অ্যাপ `veb.Middleware[Context]` এমবেড না করলে কম্পাইলার রিপোর্ট করে `` unknown method or field: `App.use` ``।

## স্ট্যাটিক ফাইল

`veb.StaticHandler` এমবেড করে একটি ডিরেক্টরি মাউন্ট করুন:

```v no_run
import veb

struct App {
	veb.StaticHandler
}

struct Context {
	veb.Context
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Static file server')
}

fn main() {
	mut app := &App{}
	app.mount_static_folder_at('public', '/assets') or {
		eprintln('cannot serve assets: ${err}')
		return
	}
	veb.run[App, Context](mut app, 8080)
}
```

তাহলে `public/style.css` সার্ভ হয় `/assets/style.css`-এ। `handle_static('public',
false)` ফোল্ডারটি নিজের নামে মাউন্ট করে (`/public/...`), আর `true` পাঠালে সাইট রুটে। দুটোই Result দেয় কারণ ডিরেক্টরিটি থাকতে হবে আর পড়া যেতে হবে।
