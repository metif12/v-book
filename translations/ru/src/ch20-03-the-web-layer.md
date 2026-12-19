# The Web Layer

Veb разобран в [главе 15](ch15-veb-web-framework.md); коротко: структура `Context`,
встраивающая `veb.Context`, структура `App`, держащая общее
состояние, и методы с аннотациями маршрутов:

```v no_run
import veb

struct Context {
	veb.Context
}

struct App {}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`veb.run` запускает сервер и никогда не возвращается, поэтому эти блоки
помечены `v no_run`: `v -check` их всё равно компилирует, но запуск
блокировался бы навсегда.

Аргумент контекста должен быть `mut` - методы ответа пишут через него, -
а обработчик возвращает `veb.Result` - то, что производят `ctx.text`, `ctx.json`
и подобные.
