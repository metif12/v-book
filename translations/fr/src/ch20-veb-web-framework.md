# Chapitre 20 : Framework Web Veb

`veb` est le framework web de V, livré avec la bibliothèque standard. Il remplace l'ancien framework `vweb`, qui ne fait plus partie de vlib. Il vous donne une table de routes, des paramètres de chemin typés, des réponses JSON et HTML, du middleware, le service de fichiers statiques et des templates compilés, dans une petite API. Une application est une struct, une requête est une struct, et une route est une méthode avec un attribut. Le tout se compile en un seul binaire, templates compris.

Les exemples de cette page qui démarrent un serveur sont compilés mais pas exécutés (`v no_run`), parce qu'un serveur bloque jusqu'à ce qu'on l'arrête.


## Dans ce chapitre

- [Une première app](ch20-01-a-first-app.md)
- [Requêtes et réponses](ch20-02-requests-and-responses.md)
- [Middleware et fichiers statiques](ch20-03-middleware-and-static-files.md)
- [Templates](ch20-04-templates.md)
- [Injection de dépendances](ch20-05-dependency-injection.md)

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

[Chapitre 21 : ORM et bases de données](ch21-orm.md)
