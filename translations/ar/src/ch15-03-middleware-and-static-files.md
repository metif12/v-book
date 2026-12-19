# Middleware and Static Files

يعمل Middleware حول كل مسار (أو حول مسارات مختارة). ضمّن
`veb.Middleware[Context]` في التطبيق، واكتب دالة تأخذ سياقك
وتعيد `bool`، وسجّلها:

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

أعِد `true` للمتابعة إلى المسار، و`false` للتوقف بعد أن يرسل الـ middleware
استجابته هو. `app.use(handler: ..., after: true)` يشغّل الدالة
بعد المسار بدلاً من قبله؛ و`app.route_use('/admin', handler: ...)`
يحصره بمسار. إذا لم يضمّن التطبيق `veb.Middleware[Context]`،
يبلّغ المصرِّف `` unknown method or field: `App.use` ``.

## الملفات الثابتة

ضمّن `veb.StaticHandler` واربط مجلداً:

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

يُقدَّم `public/style.css` حينها عند `/assets/style.css`. و`handle_static('public',
false)` يربط المجلد باسمه (`/public/...`)، وتمرير `true`
يربطه في جذر الموقع. كلاهما يعيد Result لأن المجلد يجب أن
يكون موجوداً وقابلاً للقراءة.
