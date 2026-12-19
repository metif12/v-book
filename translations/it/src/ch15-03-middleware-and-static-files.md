# Middleware and Static Files

Il middleware gira attorno a ogni route (o attorno a route selezionate). Incorpora
`veb.Middleware[Context]` nell'app, scrivi una funzione che prende il tuo context
e restituisce `bool`, e registrala:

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

Restituisci `true` per continuare alla route, `false` per fermarti dopo che il middleware ha
inviato la propria risposta. `app.use(handler: ..., after: true)` esegue la funzione
dopo la route invece che prima; `app.route_use('/admin', handler: ...)`
la limita a una route. Se l'app non incorpora `veb.Middleware[Context]`, il
compilatore riporta `` unknown method or field: `App.use` ``.

## File statici

Incorpora `veb.StaticHandler` e monta una directory:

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

`public/style.css` viene quindi servito su `/assets/style.css`. `handle_static('public',
false)` monta la cartella sotto il suo stesso nome (`/public/...`), e passare `true`
la monta alla radice del sito. Entrambi restituiscono un Result perché la directory deve
esistere ed essere leggibile.
