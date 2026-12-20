# Il livello web

Veb è coperto nel [Capitolo 20](ch20-veb-web-framework.md); la versione breve
è una struct `Context` che incorpora `veb.Context`, una struct `App` che contiene lo
stato condiviso, e metodi annotati con attributi di route:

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

`veb.run` avvia il server e non ritorna mai, ecco perché questi blocchi sono
marcati `v no_run`: `v -check` li compila comunque, ma eseguirne uno
bloccherebbe per sempre.

L'argomento context deve essere `mut` - i metodi di risposta scrivono attraverso
di esso - e l'handler restituisce `veb.Result`, che è ciò che producono `ctx.text`, `ctx.json`
e simili.
