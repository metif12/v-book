# The Web Layer

Veb is covered in [Chapter 15](ch15-veb-web-framework.md); the short version
is a `Context` struct embedding `veb.Context`, an `App` struct holding shared
state, and methods annotated with route attributes:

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

`veb.run` starts the server and never returns, which is why these blocks are
marked `v no_run`: `v -check` still compiles them, but running one would
block forever.

The context argument must be `mut` - the response methods write through it -
and the handler returns `veb.Result`, which is what `ctx.text`, `ctx.json`
and friends produce.
