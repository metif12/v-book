# Eine erste App

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Hello, veb!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

Vier Teile machen die App aus:

- `App` hält Zustand, der für den ganzen Prozess lebt - ein Datenbank-Handle, ein Konfigurationswert, Zähler.
- `Context` wird für jede Anfrage erzeugt und muss `veb.Context` einbetten. Er hält die Anfrage, die Antwort und alles, was Sie pro Anfrage anhängen.
- Eine Route ist eine Methode auf `App` mit einem Pfadattribut. Der Handler erhält `mut ctx Context` und gibt ein `veb.Result` zurück.
- `veb.run[App, Context](mut app, 8080)` startet den Server und blockiert für immer.

Das Weglassen der `veb.Context`-Einbettung ist ein Kompilierfehler, kein Laufzeitfehler:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

## Routen, Pfadparameter und Query-Strings

Ein Pfadsegment, geschrieben `:name`, wird zu einem Handler-Argument mit demselben Namen. Das Argument kann ein `string`, eine Ganzzahl oder ein `bool` sein; veb konvertiert den Text aus der URL und antwortet mit `400 Bad Request`, wenn die Konvertierung scheitert.

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/users/:id']
fn (app App) user(mut ctx Context, id int) veb.Result {
	return ctx.text('User ${id}')
}

@['/search']
fn (app App) search(mut ctx Context) veb.Result {
	q := ctx.query['q'] or { '(none)' }
	return ctx.text('Search: ${q}')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`/users/42` ruft `user` mit `id == 42` auf; `/users/abc` bekommt ein 400. `/search?q=v` liest den Query-Wert aus `ctx.query`, einer `map[string]string`. Eine Anfrage für `/search` ohne `q` nimmt den `or`-Zweig.

Eine Methode ohne Pfadattribut wird trotzdem geroutet, nach ihrem Namen: `fn (app App) auto(...)` antwortet unter `/auto`.
