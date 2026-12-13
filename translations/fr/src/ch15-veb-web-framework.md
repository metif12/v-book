# Chapitre 15 : Framework Web Veb

`veb` est le framework web de V, livré avec la bibliothèque standard. Il remplace l'ancien framework `vweb`, qui ne fait plus partie de vlib. Il vous donne une table de routes, des paramètres de chemin typés, des réponses JSON et HTML, du middleware, le service de fichiers statiques et des templates compilés, dans une petite API. Une application est une struct, une requête est une struct, et une route est une méthode avec un attribut. Le tout se compile en un seul binaire, templates compris.

Les exemples de cette page qui démarrent un serveur sont compilés mais pas exécutés (`v no_run`), parce qu'un serveur bloque jusqu'à ce qu'on l'arrête.

## Les bases

### Une première application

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

### Routes, paramètres de chemin et chaînes de requête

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

### Méthodes HTTP et formulaires

Un attribut peut nommer une ou plusieurs méthodes. Une route sans attribut de méthode ne répond qu'aux requêtes `GET` :

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/login'; get; post]
fn (app App) login(mut ctx Context) veb.Result {
	if ctx.req.method == .get {
		return ctx.html('<form method="post"><input name="user"></form>')
	}
	user := ctx.form['user'] or { 'anonymous' }
	return ctx.redirect('/welcome?user=${user}', typ: .see_other)
}

@['/welcome']
fn (app App) welcome(mut ctx Context) veb.Result {
	ctx.res.set_status(.accepted)
	return ctx.text('welcome')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

Pour `POST`, `PUT` et `PATCH`, les champs de formulaire décodés sont dans `ctx.form` et les fichiers téléversés dans `ctx.files`. La requête brute est dans `ctx.req`, donc `ctx.req.method`, `ctx.req.url` et `ctx.req.header` sont toujours disponibles.

### Réponses JSON

```v no_run
import veb

struct User {
	id   int
	name string
}

struct App {}

struct Context {
	veb.Context
}

@['/api/users']
fn (app App) users(mut ctx Context) veb.Result {
	users := [
		User{id: 1, name: 'Alice'},
		User{id: 2, name: 'Bob'},
	]
	return ctx.json(users)
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`ctx.json(value)` encode une valeur V en JSON et définit `Content-Type: application/json`. La réponse de la route ci-dessus est compacte : `[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty` est la variante indentée.

### Middleware

Le middleware s'exécute autour de chaque route (ou de routes choisies). Imbriquez `veb.Middleware[Context]` dans l'application, écrivez une fonction qui prend votre contexte et renvoie `bool`, et enregistrez-la :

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

Renvoie `true` pour continuer vers la route, `false` pour arrêter après que le middleware a envoyé sa propre réponse. `app.use(handler: ..., after: true)` exécute la fonction après la route au lieu d'avant ; `app.route_use('/admin', handler: ...)` la limite à une route. Si l'application n'imbrique pas `veb.Middleware[Context]`, le compilateur signale `` unknown method or field: `App.use` ``.

### Fichiers statiques

Imbriquez `veb.StaticHandler` et montez un répertoire :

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

`public/style.css` est alors servi à `/assets/style.css`. `handle_static('public', false)` monte le dossier sous son propre nom (`/public/...`), et passer `true` le monte à la racine du site. Les deux renvoient un Result car le répertoire doit exister et être lisible.

### Templates

Les templates V sont compilés, pas interprétés. `$tmpl` lit le fichier à la compilation et le transforme en code, donc un template cassé est une erreur de compilation :

```v ignore
struct Page {
	title string
	body  string
}

@['/page']
fn (app App) page(mut ctx Context) veb.Result {
	page := Page{
		title: 'My Page'
		body:  'Welcome to Veb templates!'
	}
	return ctx.html($tmpl('templates/page.html', page))
}
```

```v ignore
<h1>@page.title</h1>
<p>@page.body</p>
```

Dans le template, `@page.title` lit un champ de la struct passée à `$tmpl`. Le fichier template doit exister quand le programme est compilé ; c'est pourquoi cet exemple est marqué `v ignore` dans ce livre - l'extrait n'a pas de fichier template à lui. Quand une page n'a pas besoin de fichier template, `ctx.html('<h1>Hello</h1>')` écrit le HTML en ligne.

## Pour aller plus loin

### État de l'application et état de la requête

`App` est partagé par chaque requête, donc c'est l'endroit pour l'état de longue durée. Le récepteur du gestionnaire décide comment il est accédé : `fn (app App)` reçoit une copie de la struct (bon marché pour les petites structs), `fn (app &App)` la lit par référence, et `fn (mut app App)` laisse le gestionnaire la modifier. `Context` est par requête : mettez-y les valeurs qui appartiennent à une requête, comme un utilisateur décodé ou un formulaire analysé.

### Correspondance des routes

Les routes plus spécifiques l'emportent sur les moins spécifiques. Avec `/priority/static` et `/priority/:name` définies toutes deux, `/priority/static` va à la route statique et `/priority/other` à la route à paramètre. Un `:path...` final apparie le reste de l'URL, barre oblique initiale comprise :

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c` arrive comme `path == '/a/b/c'`. Les requêtes qu'aucune route ne couvre obtiennent la page 404 de veb ; `ctx.not_found()` l'envoie vous-même depuis une route attrape-tout.

### Gestionnaires qui peuvent échouer

Un gestionnaire peut renvoyer `!veb.Result`. Renvoyer une erreur envoie une réponse d'erreur : `500` avec un type de contenu JSON par défaut, le statut que vous avez défini avec `ctx.res.set_status` si vous en avez défini un d'abord, et un statut porté par l'erreur quand elle en a un - un fichier manquant lu avec `os.read_file` répond `404`.

```v no_run
import os
import veb

struct App {}

struct Context {
	veb.Context
}

@['/read/:path']
fn (app App) read_file(mut ctx Context, path string) !veb.Result {
	content := os.read_file(path)!
	return ctx.text(content)
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

Le `!` sur `os.read_file(path)` propage l'échec à veb ; il n'y a pas de bloc `or` dans le gestionnaire.

### `run` versus `run_at`

`veb.run[App, Context](mut app, port)` est la forme courte : elle appelle `run_at` et panique si le serveur ne peut pas démarrer. `veb.run_at` prend des `RunParams` nommés et renvoie un Result, donc vous pouvez gérer vous-même un port occupé :

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### Les réponses en détail

Un `veb.Result` est une struct marqueur opaque : le gestionnaire remplit `ctx.res` (une `http.Response`), généralement via `ctx.text()` et ses amies, et le renvoie.

| Appel | Effet |
|---|---|
| `ctx.text(s)` | 200, `text/plain`, corps `s` |
| `ctx.html(s)` | 200, `text/html`, corps `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200, `application/json` |
| `ctx.file(path)` | Envoie un fichier avec un type de contenu deviné |
| `ctx.no_content()` | 204 sans corps |
| `ctx.redirect(url, typ: .see_other)` | 303 vers `url` (autres types : `.found`, `.moved_permanently`, `.temporary_redirect`, `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | Change le statut de la réponse |
| `ctx.set_header(.content_type, 'text/csv')` | Définit un en-tête standard |
| `ctx.set_custom_header('X-Id', '7') or {}` | Définit n'importe quel en-tête |
| `ctx.set_cookie(http.Cookie{ ... })` | Ajoute un en-tête `Set-Cookie` |
| `ctx.get_cookie('token') or { '' }` | Lit un cookie de la requête |

### Concurrence et le serveur

`veb.run` bloque, donc tout ce qui doit se produire en même temps que le serveur doit être démarré avant lui - ou dans un middleware ou un gestionnaire. Les gestionnaires eux-mêmes peuvent utiliser les outils de concurrence du chapitre précédent : démarrez du travail d'arrière-plan avec `spawn`, partagez l'état de l'application avec prudence, et rappelez-vous que `App` est partagé entre les requêtes tandis que `Context` ne l'est pas.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `Context` n'imbrique pas `veb.Context` | Erreur de compilation sur un type de contexte non pris en charge | Imbriquez `veb.Context` |
| Enregistrer un middleware sans imbriquer `veb.Middleware[Context]` | Erreur de compilation : unknown method `App.use` | Imbriquez la struct de middleware |
| Démarrer le serveur sans `veb.run` | Le programme compile, ne fait rien, sort | Appelez `veb.run[App, Context](mut app, port)` |
| Lire une valeur de requête absente sans `or` | Vous obtenez la valeur zéro de la map (`''`), pas une erreur | Utilisez `ctx.query['q'] or { default }` |
| Paramètre de chemin du mauvais type | `400 Bad Request` à l'exécution | Utilisez `string`, un entier, ou `bool` |
| Croire qu'un fichier dans un bloc `v` lance un serveur | Le bloc bloquerait pour toujours | Marquez les exemples serveur `v no_run` |
| Monter un répertoire inexistant | `mount_static_folder_at` renvoie une erreur | Gérez la branche `or` |

## Référence

Attributs de route :

| Attribut | Signification |
|---|---|
| `@['/path']` | Route GET à `/path` |
| `@['/path'; post]` | POST uniquement |
| `@['/path'; get; post]` | Les deux méthodes |
| `@[get]` | Attribut de méthode seul, chemin tiré du nom de la fonction |
| `@['/users/:id']` | Paramètre de chemin passé en argument |
| `@['/:path...']` | Paramètre attrape-tout |

Membres du contexte :

| Membre | Type / usage |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | `map[string]string` des paramètres d'URL |
| `ctx.form` | `map[string]string` des champs de formulaire décodés |
| `ctx.files` | Fichiers téléversés |
| `ctx.text/html/json/file/no_content` | Construisent la réponse |
| `ctx.redirect` | Réponse de redirection |
| `ctx.ip()` | Adresse du client telle que vue par le serveur |

Structs d'application à imbriquer :

| Struct | Donne à l'application |
|---|---|
| `veb.Middleware[Context]` | `use`, `route_use` |
| `veb.StaticHandler` | Le service de fichiers statiques |

## Exercices

1. Ajoutez une route `/hello/:name` qui répond `Hello, <name>!` et une route `/hello` qui répond `Hello, stranger!`.
2. Écrivez un middleware qui compte les requêtes dans un champ d'`App` et renvoie le compte dans un en-tête `X-Request-Count`.
3. Servez un dossier `public` à `/assets`, ajoutez un `index.html`, et faites rediriger `/` vers `/assets/index.html`.

## Suivant

[Chapitre 16 : Interop C](ch16-c-interop.md)
