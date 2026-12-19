# Middleware and Static Files

Middleware berjalan di sekitar setiap route (atau di sekitar route terpilih). Sematkan `veb.Middleware[Context]` di aplikasi, tulis fungsi yang menerima context Anda dan mengembalikan `bool`, lalu daftarkan:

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

Kembalikan `true` untuk melanjutkan ke route, `false` untuk berhenti setelah middleware mengirim responsnya sendiri. `app.use(handler: ..., after: true)` menjalankan fungsi setelah route alih-alih sebelumnya; `app.route_use('/admin', handler: ...)` membatasinya ke satu route. Jika aplikasi tidak menyematkan `veb.Middleware[Context]`, kompiler melaporkan `` unknown method or field: `App.use` ``.

## File statis

Sematkan `veb.StaticHandler` dan mount sebuah direktori:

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

`public/style.css` lalu disajikan di `/assets/style.css`. `handle_static('public', false)` me-mount folder itu dengan namanya sendiri (`/public/...`), dan memberi `true` me-mount-nya di akar situs. Keduanya mengembalikan Result karena direktorinya harus ada dan bisa dibaca.
