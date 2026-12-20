# La prima app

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

Quattro pezzi compongono l'app:

- `App` contiene lo stato che vive per tutto il processo - un handle di database, un
  valore di configurazione, contatori.
- `Context` viene creato per ogni richiesta e deve incorporare `veb.Context`. Contiene
  la richiesta, la risposta, e qualsiasi cosa tu colleghi per richiesta.
- Una route è un metodo su `App` con un attributo di percorso. L'handler riceve
  `mut ctx Context` e restituisce un `veb.Result`.
- `veb.run[App, Context](mut app, 8080)` avvia il server e blocca per sempre.

Omettere l'incorporamento di `veb.Context` è un errore di compilazione, non di runtime:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

## Route, parametri di percorso e query string

Un segmento di percorso scritto `:name` diventa un argomento dell'handler con lo stesso nome.
L'argomento può essere una `string`, un intero, o un `bool`; veb converte il testo
dall'URL e risponde `400 Bad Request` quando la conversione fallisce.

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

`/users/42` chiama `user` con `id == 42`; `/users/abc` ottiene un 400. `/search?q=v`
legge il valore della query da `ctx.query`, una `map[string]string`. Una richiesta a
`/search` senza `q` prende il ramo `or`.

Un metodo senza attributo di percorso viene comunque instradato, per nome: `fn (app App)
auto(...)` risponde a `/auto`.
