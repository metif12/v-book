# باب ۱۵: Veb ویب فریم ورک

`veb` V کا ویب فریم ورک ہے، جو معیاری لائبریری کے ساتھ آتا ہے۔ یہ پرانے `vweb`
فریم ورک کی جگہ لیتا ہے، جو اب vlib کا حصہ نہیں۔ یہ آپ کو ایک چھوٹی API میں
روٹ ٹیبل، ٹائپ شدہ پاتھ پیرامیٹرز، JSON اور HTML جوابات، مڈل ویئر، اسٹیٹک
فائل سروس، اور کمپائل ٹائم ٹیمپلیٹس دیتا ہے۔ ایپ ایک struct ہے، درخواست
ایک struct ہے، اور روٹ ایک میتھڈ ہے جس پر ایٹریبیوٹ ہے۔ پوری چیز، ٹیمپلیٹس سمیت،
ایک ہی بائنری میں کمپائل ہو جاتی ہے۔

اس صفحے کی جن مثالوں میں سرور شروع ہوتا ہے، وہ کمپائل ہوتی ہیں مگر چلتی نہیں
(`v no_run`)، کیونکہ سرور روکے جانے تک رکتا ہے۔

## بنیادی باتیں

### پہلی ایپ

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

چار ٹکڑے مل کر ایپ بناتے ہیں:

- `App` وہ حالت رکھتا ہے جو پورے پروسیس تک زندہ رہے - ڈیٹا بیس ہینڈل،
  کنفگ قدر، کاؤنٹرز۔
- `Context` ہر درخواست کے لیے بنتا ہے اور اسے `veb.Context` ایمبیڈ کرنا لازم ہے۔ یہ
  درخواست، جواب، اور جو کچھ آپ فی درخواست منسلک کریں، رکھتا ہے۔
- روٹ، `App` پر ایک میتھڈ ہے جس پر پاتھ ایٹریبیوٹ ہے۔ ہینڈلر `mut ctx Context`
  وصول کرتا ہے اور `veb.Result` واپس کرتا ہے۔
- `veb.run[App, Context](mut app, 8080)` سرور شروع کرتا ہے اور ہمیشہ کے لیے رکتا ہے۔

`veb.Context` ایمبیڈ کرنا چھوڑ دینا کمپائل خرابی ہے، رن ٹائم نہیں:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

### روٹس، پاتھ پیرامیٹرز اور کوئری اسٹرنگز

`:name` لکھا گیا پاتھ سیگمنٹ اسی نام کی ہینڈلر دلیل بن جاتا ہے۔
دلیل `string`، کوئی انٹیجر، یا `bool` ہو سکتی ہے؛ veb URL سے متن کنورٹ کرتا ہے
اور کنورژن ناکام ہونے پر `400 Bad Request` جواب دیتا ہے۔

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

`/users/42` فنکشن `user` کو `id == 42` کے ساتھ بلاتا ہے؛ `/users/abc` کو 400 ملتا ہے۔
`/search?q=v` کوئری قدر `ctx.query` سے پڑھتا ہے، جو ایک `map[string]string` ہے۔
`q` کے بغیر `/search` کی درخواست `or` شاخ لے لیتی ہے۔

کوئی پاتھ ایٹریبیوٹ نہ رکھنے والا میتھڈ بھی روٹڈ ہوتا ہے، اپنے نام سے: `fn (app App)
auto(...)`، `/auto` پر جواب دیتا ہے۔

### HTTP میتھڈز اور فارمز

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

### JSON جوابات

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

### مڈل ویئر

مڈل ویئر ہر روٹ کے گرد چلتا ہے (یا منتخب روٹس کے گرد)۔ ایپ میں
`veb.Middleware[Context]` ایمبیڈ کریں، ایسا فنکشن لکھیں جو آپ کا کانٹیکسٹ لے اور
`bool` واپس کرے، اور اسے رجسٹر کریں:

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

روٹ تک جانے کے لیے `true` واپس کریں، مڈل ویئر کے اپنا جواب بھیجنے کے بعد رکنے کے لیے `false`۔
`app.use(handler: ..., after: true)` فنکشن کو روٹ کے بعد چلاتا ہے، پہلے نہیں؛ `app.route_use('/admin', handler: ...)`
اسے ایک روٹ تک محدود کرتا ہے۔ اگر ایپ `veb.Middleware[Context]` ایمبیڈ نہ کرے تو
کمپائلر کہتا ہے `` unknown method or field: `App.use` ``۔

### اسٹیٹک فائلیں

`veb.StaticHandler` ایمبیڈ کریں اور کوئی ڈائریکٹری ماؤنٹ کریں:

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

پھر `public/style.css`، `/assets/style.css` پر سروس ہوتا ہے۔ `handle_static('public',
false)` فولڈر کو اس کے اپنے نام کے نیچے ماؤنٹ کرتا ہے (`/public/...`)، اور `true` دینا
اسے سائٹ روٹ پر ماؤنٹ کرتا ہے۔ دونوں Result واپس کرتے ہیں کیونکہ ڈائریکٹری کا
موجود اور قابلِ قرأت ہونا لازم ہے۔

### ٹیمپلیٹس

V ٹیمپلیٹس کمپائل ہوتے ہیں، تفسیر نہیں ہوتے۔ `$tmpl` کمپائل
ٹائم پر فائل پڑھ کر اسے کوڈ میں بدل دیتا ہے، اس لیے ٹوٹا ٹیمپلیٹ کمپائلر کی خرابی ہے:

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

ٹیمپلیٹ کے اندر `@page.title`، `$tmpl` کو دیے گئے struct کی فیلڈ پڑھتا ہے۔ پروگرام کمپائل ہوتے وقت ٹیمپلیٹ فائل موجود ہونی چاہیے؛ اسی لیے
اس کتاب میں یہ مثال `v ignore` نشان زد ہے - اس اسنیپٹ کی اپنی کوئی ٹیمپلیٹ
فائل نہیں۔ جب صفحے کو ٹیمپلیٹ فائل درکار نہ ہو،
`ctx.html('<h1>Hello</h1>')` HTML اِن لائن لکھ دیتا ہے۔

## گہرا جائزہ

### ایپ کی حالت اور درخواست کی حالت

`App` ہر درخواست میں مشترک ہے، اس لیے طویل المدتی حالت کی جگہ وہی ہے۔
ہینڈلر کا ریسیور طے کرتا ہے کہ اس تک کیسے رسائی ہوگی: `fn (app App)` struct کی کاپی لیتا ہے
(چھوٹے structs کے لیے سستا)، `fn (app &App)` اسے حوالے سے پڑھتا ہے، اور
`fn (mut app App)` ہینڈلر کو اسے بدلنے دیتا ہے۔ `Context` فی درخواست ہے: وہاں
ایسی قدریں رکھیں جو ایک درخواست کی ہوں، جیسے ڈی کوڈ شدہ صارف یا پارس شدہ
فارم۔

### روٹ میچنگ

زیادہ مخصوص روٹس کم مخصوص پر جیتتے ہیں۔ جب `/priority/static`
اور `/priority/:name` دونوں ہوں، `/priority/static` اسٹیٹک روٹ پر جاتا ہے اور
`/priority/other` پیرامیٹر روٹ پر۔ آخر میں `:path...` URL کے باقی حصے سے مطابقت کرتا ہے،
شروع کا سلیش بھی شامل:

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c`، `path == '/a/b/c'` کے طور پر آتا ہے۔ جن درخواستوں سے کوئی روٹ مطابقت نہ رکھے، انہیں veb کا
404 صفحہ ملتا ہے؛ `ctx.not_found()` آپ خود catch-all روٹ سے بھیج سکتے ہیں۔

### ناکام ہو سکنے والے ہینڈلرز

ہینڈلر `!veb.Result` واپس کر سکتا ہے۔ خرابی واپس کرنا خرابی کا جواب بھیجتا ہے:
ڈیفالٹ طور پر `500`، JSON کانٹینٹ ٹائپ کے ساتھ، `ctx.res.set_status` سے سیٹ کیا گیا اسٹیٹس اگر آپ پہلے سیٹ کریں، اور
خرابی کا اٹھایا ہوا اسٹیٹس جب اس میں ہو - `os.read_file` سے غائب فائل پڑھنا `404` جواب دیتا ہے۔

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

`os.read_file(path)` پر `!` ناکامی کو veb تک بھیج دیتا ہے؛ ہینڈلر میں کوئی
`or` بلاک نہیں۔

### `run` بمقابلہ `run_at`

`veb.run[App, Context](mut app, port)` مختصر شکل ہے: یہ `run_at` بلاتا ہے اور
سرور شروع نہ ہو سکے تو پینک کرتا ہے۔ `veb.run_at` نام والا `RunParams` لیتا ہے اور
Result واپس کرتا ہے، اس لیے آپ مصروف پورٹ خود سنبھال سکتے ہیں:

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### جوابات تفصیل سے

`veb.Result` ایک مبہم مارکر struct ہے: ہینڈلر `ctx.res` (ایک
`http.Response`) بھرتا ہے، عام طور پر `ctx.text()` وغیرہ کے ذریعے، اور اسے واپس کرتا ہے۔

| کال | اثر |
|---|---|
| `ctx.text(s)` | 200، `text/plain`، باڈی `s` |
| `ctx.html(s)` | 200، `text/html`، باڈی `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200، `application/json` |
| `ctx.file(path)` | اندازہ لگائے کانٹینٹ ٹائپ کے ساتھ فائل بھیجیں |
| `ctx.no_content()` | 204 بغیر باڈی |
| `ctx.redirect(url, typ: .see_other)` | `url` پر 303 (دوسری ٹائپس: `.found`، `.moved_permanently`، `.temporary_redirect`، `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | جواب کا اسٹیٹس بدلیں |
| `ctx.set_header(.content_type, 'text/csv')` | معیاری ہیڈر سیٹ کریں |
| `ctx.set_custom_header('X-Id', '7') or {}` | کوئی بھی ہیڈر سیٹ کریں |
| `ctx.set_cookie(http.Cookie{ ... })` | `Set-Cookie` ہیڈر شامل کریں |
| `ctx.get_cookie('token') or { '' }` | درخواست سے کوکی پڑھیں |

### ہم آہنگی اور سرور

`veb.run` رکتا ہے، اس لیے جو کچھ سرور کے ساتھ ساتھ ہونا چاہیے وہ اس سے پہلے شروع کرنا ہوگا -
یا مڈل ویئر یا ہینڈلر میں۔ ہینڈلرز خود پچھلے
باب کے ہم آہنگی کے اوزار استعمال کر سکتے ہیں: `spawn` سے پس منظر کا کام شروع کریں،
ایپ کی حالت احتیاط سے شیئر کریں، اور یاد رکھیں کہ `App` درخواستوں کے درمیان مشترک ہے
جبکہ `Context` نہیں۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `Context`، `veb.Context` ایمبیڈ نہ کرے | غیر معاون کانٹیکسٹ ٹائپ کے بارے میں کمپائل خرابی | `veb.Context` ایمبیڈ کریں |
| `veb.Middleware[Context]` ایمبیڈ کیے بغیر مڈل ویئر رجسٹر کرنا | کمپائل خرابی: unknown method `App.use` | مڈل ویئر struct ایمبیڈ کریں |
| `veb.run` کے بغیر سرور شروع کرنا | پروگرام کمپائل ہوتا ہے، کچھ نہیں کرتا، ختم ہو جاتا ہے | `veb.run[App, Context](mut app, port)` بلائیں |
| غائب کوئری قدر `or` کے بغیر پڑھنا | آپ کو میپ کی صفر قدر (`''`) ملتی ہے، خرابی نہیں | `ctx.query['q'] or { default }` استعمال کریں |
| غلط ٹائپ کا پاتھ پیرامیٹر | رن ٹائم پر `400 Bad Request` | `string`، کوئی انٹیجر، یا `bool` استعمال کریں |
| یہ سمجھنا کہ `v` بلاک میں فائل سرور چلاتی ہے | بلاک ہمیشہ کے لیے رک جائے گا | سرور کی مثالیں `v no_run` نشان زد کریں |
| غیر موجود ڈائریکٹری ماؤنٹ کرنا | `mount_static_folder_at` خرابی واپس کرتا ہے | `or` شاخ سنبھالیں |

## حوالہ

روٹ ایٹریبیوٹس:

| ایٹریبیوٹ | مطلب |
|---|---|
| `@['/path']` | `/path` پر GET روٹ |
| `@['/path'; post]` | صرف POST |
| `@['/path'; get; post]` | دونوں میتھڈز |
| `@[get]` | صرف میتھڈ والا ایٹریبیوٹ، پاتھ فنکشن کے نام سے |
| `@['/users/:id']` | پاتھ پیرامیٹر بطور دلیل |
| `@['/:path...']` | سب کچھ پکڑنے والا پیرامیٹر |

Context کے ارکان:

| رکن | ٹائپ / استعمال |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | URL پیرامیٹرز کا `map[string]string` |
| `ctx.form` | ڈی کوڈ شدہ فارم فیلڈز کا `map[string]string` |
| `ctx.files` | اپ لوڈ شدہ فائلیں |
| `ctx.text/html/json/file/no_content` | جواب بنائیں |
| `ctx.redirect` | ری ڈائریکٹ جواب |
| `ctx.ip()` | کلائنٹ کا پتہ جیسا سرور دیکھتا ہے |

ایپ میں ایمبیڈ کرنے والے structs:

| Struct | ایپ کو دیتا ہے |
|---|---|
| `veb.Middleware[Context]` | `use`، `route_use` |
| `veb.StaticHandler` | اسٹیٹک فائل سروس |

## مشقیں

1. `/hello/:name` روٹ شامل کریں جو `Hello, <name>!` جواب دے، اور `/hello`
   روٹ جو `Hello, stranger!` جواب دے۔
2. ایسا مڈل ویئر لکھیں جو `App` کی فیلڈ میں درخواستیں گنے اور گنتی
   `X-Request-Count` ہیڈر میں واپس کرے۔
3. `public` فولڈر `/assets` پر سروس کریں، `index.html` شامل کریں، اور `/` کو
   `/assets/index.html` پر ری ڈائریکٹ کرائیں۔

## اگلا

[باب ۱۶: C انٹراپ](ch16-c-interop.md)
