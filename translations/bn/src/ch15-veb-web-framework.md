# অধ্যায় 15: Veb ওয়েব ফ্রেমওয়ার্ক

`veb` হল V-এর ওয়েব ফ্রেমওয়ার্ক, স্ট্যান্ডার্ড লাইব্রেরির সাথে আসে। এটি পুরনো `vweb` ফ্রেমওয়ার্কের বিকল্প, যা আর vlib-এর অংশ নয়। এটি একটি ছোট API-তে রাউট টেবিল, টাইপযুক্ত পাথ প্যারামিটার, JSON ও HTML রেসপন্স, মিডলওয়্যার, স্ট্যাটিক ফাইল সার্ভিং আর কম্পাইল-টাইম টেমপ্লেট দেয়। একটি অ্যাপ হল struct, একটি রিকোয়েস্ট struct, আর একটি রাউট attribute-ওয়ালা মেথড। পুরোটা একটি একক বাইনারিতে কম্পাইল হয়, টেমপ্লেটসহ।

এই পৃষ্ঠার যে উদাহরণগুলো সার্ভার চালু করে সেগুলো কম্পাইল হয় কিন্তু রান হয় না (`v no_run`), কারণ সার্ভার থামানো পর্যন্ত ব্লক করে।

## মূল বিষয়

### প্রথম অ্যাপ

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Hello, veb!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

চারটি টুকরো মিলে অ্যাপ হয়:

- `App` এমন অবস্থা ধরে যা পুরো প্রসেস জুড়ে থাকে - ডেটাবেস হ্যান্ডেল, একটি
  কনফিগ মান, কাউন্টার।
- `Context` প্রতিটি রিকোয়েস্টে তৈরি হয় আর অবশ্যই `veb.Context` এমবেড করবে। এটি
  রিকোয়েস্ট, রেসপন্স, আর প্রতি রিকোয়েস্টে যা যুক্ত করেন তা ধরে।
- রাউট হল `App`-এর মেথড, পাথ attribute সহ। হ্যান্ডলার `mut ctx Context` পায় আর
  `veb.Result` ফেরত দেয়।
- `veb.run[App, Context](mut app, 8080)` সার্ভার শুরু করে আর চিরকাল ব্লক করে।

`veb.Context` এমবেড বাদ দেওয়া রানটাইম নয়, কম্পাইল এরর:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

### রাউট, পাথ প্যারামিটার আর query string

`:name` লেখা পাথ সেগমেন্ট একই নামের হ্যান্ডলার আর্গুমেন্টে পরিণত হয়। আর্গুমেন্ট `string`, ইন্টিজার বা `bool` হতে পারে; veb URL থেকে টেক্সট রূপান্তর করে আর রূপান্তর ব্যর্থ হলে `400 Bad Request` উত্তর দেয়।

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/users/:id']
fn (app App) user(mut ctx Context, id int) veb.Result {
	return ctx.text('User ${id}')
}

@['/search']
fn (app App) search(mut ctx Context) veb.Result {
	q := ctx.query['q'] or { '(none)' }
	return ctx.text('Search: ${q}')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`/users/42` `id == 42` দিয়ে `user` কল করে; `/users/abc` 400 পায়। `/search?q=v` query মান `ctx.query` থেকে পড়ে, যা `map[string]string`। `q` ছাড়া `/search`-এর রিকোয়েস্ট `or` শাখায় যায়।

পাথ attribute না থাকা মেথডও রাউট হয়, তার নাম দিয়ে: `fn (app App)
auto(...)` উত্তর দেয় `/auto`-তে।

### HTTP মেথড আর ফর্ম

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

### JSON রেসপন্স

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

### মিডলওয়্যার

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

### স্ট্যাটিক ফাইল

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

### টেমপ্লেট

V টেমপ্লেট কম্পাইল হয়, ইন্টারপ্রেট নয়। `$tmpl` কম্পাইল টাইমে ফাইল পড়ে তাকে কোডে বদলায়, তাই ভাঙা টেমপ্লেট কম্পাইলার এরর:

```v ignore
struct Page {
	title string
	body  string
}

@['/page']
fn (app App) page(mut ctx Context) veb.Result {
	page := Page{
		title: 'My Page'
		body:  'Welcome to Veb templates!'
	}
	return ctx.html($tmpl('templates/page.html', page))
}
```

```v ignore
<h1>@page.title</h1>
<p>@page.body</p>
```

টেমপ্লেটের ভিতরে `@page.title` `$tmpl`-এ পাঠানো struct-এর একটি ফিল্ড পড়ে। প্রোগ্রাম কম্পাইল হওয়ার সময় টেমপ্লেট ফাইলটি থাকতে হবে; এজন্যই এই বইয়ে উদাহরণটি `v ignore` চিহ্নিত - স্নিপেটের নিজের কোনো টেমপ্লেট ফাইল নেই। পৃষ্ঠায় টেমপ্লেট ফাইল দরকার না হলে `ctx.html('<h1>Hello</h1>')` HTML সরাসরি লেখে।

## আরও গভীরে

### App state আর request state

`App` প্রতিটি রিকোয়েস্টে ভাগ হয়, তাই দীর্ঘস্থায়ী অবস্থার জায়গা এটিই। হ্যান্ডলার receiver ঠিক করে কীভাবে অ্যাক্সেস হবে: `fn (app App)` struct-এর কপি পায় (ছোট struct-এ সস্তা), `fn (app &App)` রেফারেন্স দিয়ে পড়ে, আর `fn (mut app App)` হ্যান্ডলারকে তা বদলাতে দেয়। `Context` প্রতি রিকোয়েস্টে: এক রিকোয়েস্টের জিনিস সেখানে রাখুন, যেমন ডিকোড করা user বা parse করা ফর্ম।

### রাউট মেলা

আরও নির্দিষ্ট রাউট কম নির্দিষ্টের চেয়ে জেতে। `/priority/static` আর `/priority/:name` দুটোই থাকলে `/priority/static` স্ট্যাটিক রাউটে যায় আর `/priority/other` প্যারামিটার রাউটে। শেষে `:path...` URL-এর বাকি অংশ মেলে, প্রথম স্ল্যাশসহ:

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c` আসে `path == '/a/b/c'` হিসেবে। কোনো রাউট না মেলা রিকোয়েস্ট veb-এর 404 পৃষ্ঠা পায়; catch-all রাউট থেকে `ctx.not_found()` নিজে পাঠায়।

### যে হ্যান্ডলার ফেল করতে পারে

হ্যান্ডলার `!veb.Result` ফেরত দিতে পারে। এরর ফেরত দিলে এরর রেসপন্স যায়: ডিফল্টে JSON কনটেন্ট টাইপসহ `500`, আগে সেট করলে `ctx.res.set_status` দিয়ে সেট করা স্ট্যাটাস, আর এররে স্ট্যাটাস থাকলে সেটি - `os.read_file` দিয়ে পড়া অনুপস্থিত ফাইল `404` উত্তর দেয়।

```v no_run
import os
import veb

struct App {}

struct Context {
	veb.Context
}

@['/read/:path']
fn (app App) read_file(mut ctx Context, path string) !veb.Result {
	content := os.read_file(path)!
	return ctx.text(content)
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`os.read_file(path)`-এর `!` ব্যর্থতা veb-এর কাছে প্রোপাগেট করে; হ্যান্ডলারে কোনো `or` ব্লক নেই।

### `run` বনাম `run_at`

`veb.run[App, Context](mut app, port)` সংক্ষিপ্ত রূপ: এটি `run_at` কল করে আর সার্ভার শুরু না হলে প্যানিক করে। `veb.run_at` নামসহ `RunParams` নেয় আর Result ফেরত দেয়, তাই ব্যস্ত পোর্ট নিজেই সামলাতে পারেন:

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### রেসপন্স বিস্তারিত

`veb.Result` একটি অস্পষ্ট চিহ্ন-সদৃশ struct: হ্যান্ডলার `ctx.res` (একটি `http.Response`) পূরণ করে, সাধারণত `ctx.text()` আর তার বন্ধুদের মাধ্যমে, আর তা ফেরত দেয়।

| কল | প্রভাব |
|---|---|
| `ctx.text(s)` | 200, `text/plain`, বডি `s` |
| `ctx.html(s)` | 200, `text/html`, বডি `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200, `application/json` |
| `ctx.file(path)` | অনুমান করা কনটেন্ট টাইপসহ ফাইল পাঠায় |
| `ctx.no_content()` | বডিহীন 204 |
| `ctx.redirect(url, typ: .see_other)` | `url`-এ 303 (অন্য ধরন: `.found`, `.moved_permanently`, `.temporary_redirect`, `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | রেসপন্সের স্ট্যাটাস বদলায় |
| `ctx.set_header(.content_type, 'text/csv')` | স্ট্যান্ডার্ড হেডার সেট করে |
| `ctx.set_custom_header('X-Id', '7') or {}` | যেকোনো হেডার সেট করে |
| `ctx.set_cookie(http.Cookie{ ... })` | একটি `Set-Cookie` হেডার যোগ করে |
| `ctx.get_cookie('token') or { '' }` | রিকোয়েস্ট থেকে কুকি পড়ে |

### কনকারেন্সি আর সার্ভার

`veb.run` ব্লক করে, তাই সার্ভারের পাশাপাশি যা ঘটতে হবে তা তার আগে শুরু করতে হবে - বা মিডলওয়্যারে বা হ্যান্ডলারে। হ্যান্ডলার নিজেরাই আগের অধ্যায়ের কনকারেন্সি হাতিয়ার ব্যবহার করতে পারে: `spawn` দিয়ে ব্যাকগ্রাউন্ড কাজ শুরু করুন, অ্যাপ অবস্থা সাবধানে ভাগ করুন, আর মনে রাখুন `App` রিকোয়েস্ট জুড়ে ভাগ হয় কিন্তু `Context` নয়।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `Context` `veb.Context` এমবেড করে না | অসমর্থিত context টাইপ নিয়ে কম্পাইল এরর | `veb.Context` এমবেড করুন |
| `veb.Middleware[Context]` এমবেড না করে মিডলওয়্যার রেজিস্টার | কম্পাইল এরর: unknown method `App.use` | মিডলওয়্যার struct এমবেড করুন |
| `veb.run` ছাড়া সার্ভার শুরু | প্রোগ্রাম কম্পাইল হয়, কিছু করে না, বেরিয়ে যায় | `veb.run[App, Context](mut app, port)` কল করুন |
| `or` ছাড়া অনুপস্থিত query মান পড়া | ম্যাপের শূন্য মান (`''`) পাবেন, এরর নয় | `ctx.query['q'] or { default }` ব্যবহার করুন |
| ভুল টাইপের পাথ প্যারামিটার | রানটাইমে `400 Bad Request` | `string`, একটি ইন্টিজার, বা `bool` ব্যবহার করুন |
| `v` ব্লকে ফাইল সার্ভার চালাবে ভাবা | ব্লক চিরকাল ব্লক করত | সার্ভার উদাহরণ `v no_run` চিহ্নিত করুন |
| না থাকা ডিরেক্টরি মাউন্ট | `mount_static_folder_at` এরর ফেরত দেয় | `or` শাখা সামলান |

## রেফারেন্স

রাউট attribute:

| Attribute | অর্থ |
|---|---|
| `@['/path']` | `/path`-এ GET রাউট |
| `@['/path'; post]` | শুধু POST |
| `@['/path'; get; post]` | দুই মেথড |
| `@[get]` | শুধু-মেথড attribute, পাথ ফাংশনের নাম থেকে |
| `@['/users/:id']` | পাথ প্যারামিটার আর্গুমেন্ট হিসেবে |
| `@['/:path...']` | Catch-all প্যারামিটার |

Context সদস্য:

| সদস্য | টাইপ / ব্যবহার |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | URL প্যারামিটারের `map[string]string` |
| `ctx.form` | ডিকোড করা ফর্ম ফিল্ডের `map[string]string` |
| `ctx.files` | আপলোড করা ফাইল |
| `ctx.text/html/json/file/no_content` | রেসপন্স গড়ে |
| `ctx.redirect` | রিডাইরেক্ট রেসপন্স |
| `ctx.ip()` | সার্ভার যেভাবে দেখে ক্লায়েন্টের ঠিকানা |

এমবেড করার App struct:

| Struct | অ্যাপকে যা দেয় |
|---|---|
| `veb.Middleware[Context]` | `use`, `route_use` |
| `veb.StaticHandler` | স্ট্যাটিক ফাইল সার্ভিং |

## অনুশীলনী

1. `/hello/:name` রাউট যোগ করুন যা `Hello, <name>!` উত্তর দেয়, আর `/hello`
   রাউট যা `Hello, stranger!` উত্তর দেয়।
2. এমন মিডলওয়্যার লিখুন যা `App` ফিল্ডে রিকোয়েস্ট গোনে আর `X-Request-Count`
   হেডারে সংখ্যাটি ফেরত দেয়।
3. `/assets`-এ `public` ফোল্ডার সার্ভ করুন, একটি `index.html` যোগ করুন, আর `/`
   থেকে `/assets/index.html`-এ রিডাইরেক্ট করুন।

## পরবর্তী

[অধ্যায় 16: C ইন্টরপ](ch16-c-interop.md)
