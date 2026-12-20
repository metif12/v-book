# Middleware и статические файлы

Middleware выполняется вокруг каждого маршрута (или вокруг выбранных маршрутов). Встройте
`veb.Middleware[Context]` в приложение, напишите функцию, принимающую ваш контекст
и возвращающую `bool`, и зарегистрируйте её:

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

Верните `true`, чтобы перейти к маршруту, `false` - чтобы остановиться после того, как
middleware отправит собственный ответ. `app.use(handler: ..., after: true)` выполняет функцию
после маршрута вместо до него; `app.route_use('/admin', handler: ...)`
ограничивает её одним маршрутом. Если приложение не встраивает `veb.Middleware[Context]`,
компилятор сообщает `` unknown method or field: `App.use` ``.

## Статические файлы

Встройте `veb.StaticHandler` и смонтируйте каталог:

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

Тогда `public/style.css` раздаётся по `/assets/style.css`. `handle_static('public',
false)` монтирует папку под её собственным именем (`/public/...`), а `true`
монтирует её в корень сайта. Обе возвращают Result, потому что каталог должен
существовать и быть читаемым.
