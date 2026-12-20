# Middleware et fichiers statiques

Le middleware s'exécute autour de chaque route (ou de routes choisies). Imbriquez `veb.Middleware[Context]` dans l'application, écrivez une fonction qui prend votre contexte et renvoie `bool`, et enregistrez-la :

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

Renvoie `true` pour continuer vers la route, `false` pour arrêter après que le middleware a envoyé sa propre réponse. `app.use(handler: ..., after: true)` exécute la fonction après la route au lieu d'avant ; `app.route_use('/admin', handler: ...)` la limite à une route. Si l'application n'imbrique pas `veb.Middleware[Context]`, le compilateur signale `` unknown method or field: `App.use` ``.

## Fichiers statiques

Imbriquez `veb.StaticHandler` et montez un répertoire :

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

`public/style.css` est alors servi à `/assets/style.css`. `handle_static('public', false)` monte le dossier sous son propre nom (`/public/...`), et passer `true` le monte à la racine du site. Les deux renvoient un Result car le répertoire doit exister et être lisible.
