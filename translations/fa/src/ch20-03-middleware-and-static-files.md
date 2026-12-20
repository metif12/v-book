# middleware و فایل‌های static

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

## فایل‌های استاتیک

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
