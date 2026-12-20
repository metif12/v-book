# Middleware e arquivos estáticos

Middleware roda em volta de toda rota (ou de rotas selecionadas). Embute
`veb.Middleware[Context]` no app, escreva uma função que recebe seu contexto
e retorna `bool`, e registre-a:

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

Retorne `true` para continuar para a rota, `false` para parar depois que o middleware
enviou sua própria resposta. `app.use(handler: ..., after: true)` roda a função
depois da rota em vez de antes; `app.route_use('/admin', handler: ...)`
limita a uma rota. Se o app não embute `veb.Middleware[Context]`, o
compilador reporta `` unknown method or field: `App.use` ``.

## Arquivos estáticos

Embute `veb.StaticHandler` e monte um diretório:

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

`public/style.css` é então servido em `/assets/style.css`. `handle_static('public',
false)` monta a pasta sob seu próprio nome (`/public/...`), e passar `true`
monta na raiz do site. Ambos retornam um Result porque o diretório precisa
existir e ser legível.
