# The Web Layer

Veb é coberto no [Capítulo 15](ch15-veb-web-framework.md); a versão curta
é uma struct `Context` embutindo `veb.Context`, uma struct `App` guardando estado
compartilhado, e métodos anotados com atributos de rota:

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

`veb.run` inicia o servidor e nunca retorna, e é por isso que esses blocos são
marcados `v no_run`: `v -check` ainda os compila, mas executar um bloquearia
para sempre.

O argumento de contexto precisa ser `mut` - os métodos de resposta escrevem através dele -
e o handler retorna `veb.Result`, que é o que `ctx.text`, `ctx.json`
e amigos produzem.
