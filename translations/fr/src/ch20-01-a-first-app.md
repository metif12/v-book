# Une première app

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

Quatre pièces composent l'application :

- `App` porte l'état qui vit pendant tout le processus - un descripteur de base de données, une valeur de configuration, des compteurs.
- `Context` est créé pour chaque requête et doit imbriquer `veb.Context`. Il porte la requête, la réponse, et tout ce que vous attachez par requête.
- Une route est une méthode sur `App` avec un attribut de chemin. Le gestionnaire reçoit `mut ctx Context` et renvoie un `veb.Result`.
- `veb.run[App, Context](mut app, 8080)` démarre le serveur et bloque indéfiniment.

Omettre l'imbrication de `veb.Context` est une erreur de compilation, pas d'exécution :

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

## Routes, paramètres de chemin et chaînes de requête

Un segment de chemin écrit `:name` devient un argument du gestionnaire du même nom. L'argument peut être un `string`, un entier, ou un `bool` ; veb convertit le texte de l'URL et répond `400 Bad Request` quand la conversion échoue.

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

`/users/42` appelle `user` avec `id == 42` ; `/users/abc` reçoit un 400. `/search?q=v` lit la valeur de requête dans `ctx.query`, une `map[string]string`. Une requête `/search` sans `q` prend la branche `or`.

Une méthode sans attribut de chemin est quand même routée, par son nom : `fn (app App) auto(...)` répond à `/auto`.
