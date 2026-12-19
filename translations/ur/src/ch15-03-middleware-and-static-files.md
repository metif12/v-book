# Middleware and Static Files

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

## اسٹیٹک فائلیں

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
