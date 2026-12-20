# Middleware ve statik dosyalar

Middleware her rotanın etrafında (ya da seçilen rotaların etrafında) çalışır. Uygulamaya `veb.Middleware[Context]` gömün, bağlamınızı alıp `bool` döndüren bir fonksiyon yazın ve onu kaydedin:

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

Rotaya devam etmek için `true`, middleware kendi yanıtını gönderdikten sonra durmak için `false` döndürün. `app.use(handler: ..., after: true)` fonksiyonu rotadan önce değil sonra çalıştırır; `app.route_use('/admin', handler: ...)` onu bir rotayla sınırlar. Uygulama `veb.Middleware[Context]` gömmüyorsa derleyici `` unknown method or field: `App.use` `` bildirir.

## Statik dosyalar

`veb.StaticHandler` gömün ve bir dizin bağlayın:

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

`public/style.css` artık `/assets/style.css`'te sunulur. `handle_static('public', false)` klasörü kendi adı altında (`/public/...`) bağlar ve `true` geçmek onu site köküne bağlar. İkisi de bir Result döndürür çünkü dizinin var ve okunabilir olması gerekir.
