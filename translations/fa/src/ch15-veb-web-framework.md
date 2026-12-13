# فصل ۱۵: فریم‌ورک وب Veb

`veb` فریم‌ورک وب V است که همراه کتابخانه استاندارد می‌آید. جای فریم‌ورک قدیمی‌تر `vweb` را می‌گیرد که دیگر بخشی از vlib نیست. جدول مسیر، پارامترهای مسیر نوع‌دار، پاسخ‌های JSON و HTML، میان‌افزار، سرو فایل‌های استاتیک و قالب‌های زمان کامپایل را در یک API کوچک به شما می‌دهد. یک برنامه یک struct است، یک درخواست یک struct است، و یک مسیر متدی با یک ویژگی است. همه چیز، از جمله قالب‌ها، به یک باینری واحد کامپایل می‌شود.

مثال‌های این صفحه که سرور راه می‌اندازند کامپایل می‌شوند اما اجرا نمی‌شوند (`v no_run`)، چون سرور تا متوقف نشود مسدود می‌ماند.

## مبانی

### اولین برنامه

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

چهار قطعه برنامه را می‌سازند:

- `App` وضعیتی را نگه می‌دارد که برای کل فرایند زنده است - یک دسته پایگاه داده، یک مقدار پیکربندی، شمارنده‌ها.
- `Context` برای هر درخواست ساخته می‌شود و باید `veb.Context` را تودرتو کند. درخواست، پاسخ و هر چیزی که برای هر درخواست ضمیمه می‌کنید را نگه می‌دارد.
- یک مسیر متدی روی `App` با یک ویژگی مسیر است. مدیریت‌کننده `mut ctx Context` می‌گیرد و یک `veb.Result` برمی‌گرداند.
- `veb.run[App, Context](mut app, 8080)` سرور را شروع می‌کند و تا ابد مسدود می‌ماند.

جا گذاشتن تودرتوسازی `veb.Context` خطای کامپایل است، نه زمان اجرا:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

### مسیرها، پارامترهای مسیر و کوئری استرینگ‌ها

بخشی از مسیر که `:name` نوشته شود به آرگومانی هم‌نام در مدیریت‌کننده تبدیل می‌شود. آرگومان می‌تواند `string`، یک عدد صحیح یا `bool` باشد؛ veb متن URL را تبدیل می‌کند و وقتی تبدیل شکست بخورد `400 Bad Request` می‌دهد.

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

`/users/42` تابع `user` را با `id == 42` فراخوانی می‌کند؛ `/users/abc` یک 400 می‌گیرد. `/search?q=v` مقدار کوئری را از `ctx.query`، یک `map[string]string`، می‌خواند. درخواست `/search` بدون `q` شاخه `or` را می‌گیرد.

متدی که ویژگی مسیر ندارد هم مسیریابی می‌شود، با نامش: `fn (app App) auto(...)` در `/auto` پاسخ می‌دهد.

### متدهای HTTP و فرم‌ها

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

### پاسخ‌های JSON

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

### میان‌افزار

میان‌افزار دور هر مسیر (یا دور مسیرهای انتخاب‌شده) اجرا می‌شود. `veb.Middleware[Context]` را در برنامه تودرتو کنید، تابعی بنویسید که context شما را می‌گیرد و `bool` برمی‌گرداند، و ثبتش کنید:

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

برای ادامه به مسیر `true` برگردانید، و برای توقف پس از اینکه میان‌افزار پاسخ خودش را فرستاد `false`. `app.use(handler: ..., after: true)` تابع را بعد از مسیر اجرا می‌کند نه پیش از آن؛ `app.route_use('/admin', handler: ...)` آن را به یک مسیر محدود می‌کند. اگر برنامه `veb.Middleware[Context]` را تودرتو نکند، کامپایلر گزارش می‌دهد `` unknown method or field: `App.use` ``.

### فایل‌های استاتیک

`veb.StaticHandler` را تودرتو کنید و یک پوشه را mount کنید:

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

`public/style.css` سپس در `/assets/style.css` سرو می‌شود. `handle_static('public', false)` پوشه را زیر نام خودش (`/public/...`) mount می‌کند و پاس دادن `true` آن را در ریشه سایت mount می‌کند. هر دو Result برمی‌گردانند چون پوشه باید وجود داشته باشد و قابل خواندن باشد.

### قالب‌ها

قالب‌های V کامپایل می‌شوند، نه تفسیر. `$tmpl` فایل را در زمان کامپایل می‌خواند و آن را به کد تبدیل می‌کند، بنابراین قالب شکسته خطای کامپایلر است:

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

داخل قالب، `@page.title` فیلدی از struct پاس‌داده‌شده به `$tmpl` را می‌خواند. فایل قالب باید هنگام کامپایل برنامه وجود داشته باشد؛ به همین دلیل این مثال در این کتاب `v ignore` علامت خورده - قطعه کد فایل قالب خودش را ندارد. وقتی صفحه‌ای به فایل قالب نیاز ندارد، `ctx.html('<h1>Hello</h1>')` HTML را درجا می‌نویسد.

## عمیق‌تر

### وضعیت App و وضعیت درخواست

`App` بین همه درخواست‌ها مشترک است، پس جای وضعیت طولانی‌عمر است. گیرنده مدیریت‌کننده تصمیم می‌گیرد چطور به آن دسترسی شود: `fn (app App)` یک کپی از struct می‌گیرد (برای struct های کوچک ارزان)، `fn (app &App)` آن را با مرجع می‌خواند، و `fn (mut app App)` به مدیریت‌کننده اجازه تغییرش را می‌دهد. `Context` به ازای هر درخواست است: مقادیری را آنجا بگذارید که به یک درخواست تعلق دارند، مثل کاربر رمزگشایی‌شده یا فرم تجزیه‌شده.

### تطبیق مسیر

مسیرهای دقیق‌تر بر مسیرهای کم‌دقت‌تر پیروز می‌شوند. با تعریف هم `/priority/static` و هم `/priority/:name`، مسیر `/priority/static` به مسیر ثابت می‌رود و `/priority/other` به مسیر پارامتری. یک `:path...` انتهایی بقیه URL را تطبیق می‌دهد، با اسلش ابتدایی:

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c` به صورت `path == '/a/b/c'` می‌رسد. درخواست‌هایی که هیچ مسیری تطبیقشان نمی‌دهد صفحه 404 veb را می‌گیرند؛ `ctx.not_found()` خودتان آن را از یک مسیر همه‌گیر می‌فرستد.

### مدیریت‌کننده‌هایی که می‌توانند شکست بخورند

یک مدیریت‌کننده می‌تواند `!veb.Result` برگرداند. برگرداندن خطا یک پاسخ خطا می‌فرستد: به‌طور پیش‌فرض `500` با نوع محتوای JSON، یا وضعیتی که با `ctx.res.set_status` اول تنظیم کردید، و وضعیتی که خطا حمل می‌کند وقتی یکی دارد - خواندن فایل گمشده با `os.read_file` پاسخ `404` می‌دهد.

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

`!` روی `os.read_file(path)` شکست را به veb منتشر می‌کند؛ هیچ بلوک `or` ای در مدیریت‌کننده نیست.

### `run` در برابر `run_at`

`veb.run[App, Context](mut app, port)` شکل کوتاه است: `run_at` را صدا می‌زند و اگر سرور نتواند راه بیفتد panic می‌کند. `veb.run_at` یک `RunParams` نام‌دار می‌گیرد و Result برمی‌گرداند، بنابراین می‌توانید خودتان پورت اشغال را مدیریت کنید:

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### پاسخ‌ها با جزئیات

یک `veb.Result` یک struct نشانه مات است: مدیریت‌کننده `ctx.res` (یک `http.Response`) را پر می‌کند، معمولاً از طریق `ctx.text()` و دوستانش، و آن را برمی‌گرداند.

| فراخوانی | اثر |
|---|---|
| `ctx.text(s)` | 200، `text/plain`، بدنه `s` |
| `ctx.html(s)` | 200، `text/html`، بدنه `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200، `application/json` |
| `ctx.file(path)` | فرستادن یک فایل با نوع محتوای حدس‌زده |
| `ctx.no_content()` | 204 بدون بدنه |
| `ctx.redirect(url, typ: .see_other)` | 303 به `url` (انواع دیگر: `.found`، `.moved_permanently`، `.temporary_redirect`، `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | تغییر وضعیت پاسخ |
| `ctx.set_header(.content_type, 'text/csv')` | تنظیم یک هدر استاندارد |
| `ctx.set_custom_header('X-Id', '7') or {}` | تنظیم هر هدری |
| `ctx.set_cookie(http.Cookie{ ... })` | افزودن هدر `Set-Cookie` |
| `ctx.get_cookie('token') or { '' }` | خواندن یک کوکی از درخواست |

### همزمانی و سرور

`veb.run` مسدود می‌کند، پس هر چیزی که باید کنار سرور اتفاق بیفتد باید پیش از آن شروع شود - یا در یک میان‌افزار یا مدیریت‌کننده. خود مدیریت‌کننده‌ها می‌توانند از ابزارهای همزمانی فصل قبل استفاده کنند: کار پس‌زمینه را با `spawn` شروع کنید، وضعیت App را با احتیاط شریک شوید، و به یاد داشته باشید `App` بین درخواست‌ها مشترک است در حالی که `Context` نیست.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `Context` که `veb.Context` را تودرتو نمی‌کند | خطای کامپایل درباره نوع context پشتیبانی‌نشده | `veb.Context` را تودرتو کنید |
| ثبت میان‌افزار بدون تودرتو کردن `veb.Middleware[Context]` | خطای کامپایل: متد ناشناخته `App.use` | struct میان‌افزار را تودرتو کنید |
| شروع سرور بدون `veb.run` | برنامه کامپایل می‌شود، هیچ کاری نمی‌کند، خارج می‌شود | `veb.run[App, Context](mut app, port)` را صدا بزنید |
| خواندن مقدار کوئری غایب بدون `or` | مقدار صفر نقشه (`''`) را می‌گیرید، نه خطا | از `ctx.query['q'] or { default }` استفاده کنید |
| پارامتر مسیر با نوع اشتباه | `400 Bad Request` در زمان اجرا | از `string`، یک عدد صحیح یا `bool` استفاده کنید |
| فرض اینکه فایلی در بلوک `v` سرور را اجرا می‌کند | بلوک تا ابد مسدود می‌ماند | مثال‌های سرور را `v no_run` علامت بزنید |
| Mount کردن پوشه‌ای که وجود ندارد | `mount_static_folder_at` خطا برمی‌گرداند | شاخه `or` را مدیریت کنید |

## مرجع

ویژگی‌های مسیر:

| ویژگی | معنی |
|---|---|
| `@['/path']` | مسیر GET در `/path` |
| `@['/path'; post]` | فقط POST |
| `@['/path'; get; post]` | هر دو متد |
| `@[get]` | ویژگی فقط متد، مسیر از نام تابع |
| `@['/users/:id']` | پارامتر مسیر که به عنوان آرگومان پاس داده می‌شود |
| `@['/:path...']` | پارامتر همه‌گیر |

اعضای Context:

| عضو | نوع / کاربرد |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | `map[string]string` از پارامترهای URL |
| `ctx.form` | `map[string]string` از فیلدهای فرم رمزگشایی‌شده |
| `ctx.files` | فایل‌های آپلودشده |
| `ctx.text/html/json/file/no_content` | ساختن پاسخ |
| `ctx.redirect` | پاسخ تغییر مسیر |
| `ctx.ip()` | آدرس کلاینت از دید سرور |

struct های App برای تودرتو کردن:

| struct | چه چیزی به برنامه می‌دهد |
|---|---|
| `veb.Middleware[Context]` | `use`، `route_use` |
| `veb.StaticHandler` | سرو فایل‌های استاتیک |

## تمرین‌ها

1. مسیر `/hello/:name` را اضافه کنید که پاسخ می‌دهد `Hello, <name>!` و مسیر `/hello` که پاسخ می‌دهد `Hello, stranger!`.
2. میان‌افزاری بنویسید که درخواست‌ها را در فیلدی از `App` می‌شمارد و تعداد را در هدر `X-Request-Count` برمی‌گرداند.
3. پوشه `public` را در `/assets` سرو کنید، یک `index.html` اضافه کنید و `/` را طوری کنید که به `/assets/index.html` تغییر مسیر دهد.

## بعدی

[فصل ۱۶: همکاری با C](ch16-c-interop.md)
