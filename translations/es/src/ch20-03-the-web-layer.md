# The Web Layer

Veb se cubre en el [Capítulo 15](ch15-veb-web-framework.md); la versión corta es un struct `Context` que incrusta `veb.Context`, un struct `App` que guarda estado compartido, y métodos anotados con atributos de ruta:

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

`veb.run` inicia el servidor y nunca retorna, por eso estos bloques están marcados `v no_run`: `v -check` igual los compila, pero ejecutar uno bloquearía para siempre.

El argumento de contexto debe ser `mut` - los métodos de respuesta escriben a través de él - y el handler devuelve `veb.Result`, que es lo que producen `ctx.text`, `ctx.json` y compañía.
