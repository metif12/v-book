# Middleware y archivos estáticos

El middleware se ejecuta alrededor de cada ruta (o de rutas seleccionadas). Incrusta `veb.Middleware[Context]` en la app, escribe una función que reciba tu contexto y devuelva `bool`, y regístrala:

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

Devuelve `true` para continuar a la ruta, `false` para detenerse después de que el middleware haya enviado su propia respuesta. `app.use(handler: ..., after: true)` ejecuta la función después de la ruta en lugar de antes; `app.route_use('/admin', handler: ...)` la limita a una ruta. Si la app no incrusta `veb.Middleware[Context]`, el compilador informa `` unknown method or field: `App.use` ``.

## Archivos estáticos

Incrusta `veb.StaticHandler` y monta un directorio:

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

`public/style.css` se sirve entonces en `/assets/style.css`. `handle_static('public', false)` monta la carpeta bajo su propio nombre (`/public/...`), y pasar `true` la monta en la raíz del sitio. Ambos devuelven un Result porque el directorio tiene que existir y ser legible.
