# Middleware and Static Files

Middleware runs around every route (or around selected routes). Embed
`veb.Middleware[Context]` in the app, write a function that takes your context
and returns `bool`, and register it:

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

Return `true` to continue to the route, `false` to stop after the middleware has
sent its own response. `app.use(handler: ..., after: true)` runs the function
after the route instead of before it; `app.route_use('/admin', handler: ...)`
limits it to a route. If the app does not embed `veb.Middleware[Context]`, the
compiler reports `` unknown method or field: `App.use` ``.

## Static files

Embed `veb.StaticHandler` and mount a directory:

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

`public/style.css` is then served at `/assets/style.css`. `handle_static('public',
false)` mounts the folder under its own name (`/public/...`), and passing `true`
mounts it at the site root. Both return a Result because the directory has to
exist and be readable.
