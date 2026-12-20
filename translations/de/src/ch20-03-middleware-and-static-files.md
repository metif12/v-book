# Middleware und statische Dateien

Middleware läuft um jede Route (oder um ausgewählte Routen). Betten Sie `veb.Middleware[Context]` in die App ein, schreiben Sie eine Funktion, die Ihren Kontext nimmt und `bool` zurückgibt, und registrieren Sie sie:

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

Geben Sie `true` zurück, um zur Route weiterzugehen, `false`, um zu stoppen, nachdem die Middleware ihre eigene Antwort gesendet hat. `app.use(handler: ..., after: true)` führt die Funktion nach der Route statt davor aus; `app.route_use('/admin', handler: ...)` beschränkt sie auf eine Route. Wenn die App `veb.Middleware[Context]` nicht einbettet, meldet der Compiler `` unknown method or field: `App.use` ``.

## Statische Dateien

Betten Sie `veb.StaticHandler` ein und mounten Sie ein Verzeichnis:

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

`public/style.css` wird dann unter `/assets/style.css` ausgeliefert. `handle_static('public', false)` mountet den Ordner unter seinem eigenen Namen (`/public/...`), und `true` übergeben mountet ihn im Site-Root. Beide geben ein Result zurück, weil das Verzeichnis existieren und lesbar sein muss.
