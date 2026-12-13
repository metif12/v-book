# Chapitre 20 : Projet final : Application web

Ce chapitre construit une petite application web de bout en bout : un annuaire d'utilisateurs servi par [Veb](ch15-veb-web-framework.md), adossé à SQLite. C'est le projet où routage, JSON, formulaires, base de données et gestion des erreurs se rencontrent dans un même programme - et où les habitudes du reste du livre décident de l'agrément du résultat.

L'application a quatre routes :

- `GET /` - une page de bienvenue
- `GET /hello/:name` - un paramètre de chemin
- `GET /users` - la liste des utilisateurs en JSON
- `POST /users` - créer un utilisateur à partir d'un champ de formulaire

La base de données est un fichier unique, `app.db`, créé au premier lancement.

## Mise en place du projet

```bash
mkdir myapp
cd myapp
v init
```

`veb` et `db.sqlite` sont tous deux livrés avec V, donc il n'y a rien à installer. Gardez le `v.mod` généré et remplacez `main.v`.

## La couche base de données

L'ORM de V transforme les structs en tables. `@[primary; sql: serial]` fait de `id` une clé primaire auto-incrémentée :

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

Un programme complet qui crée la table, insère, sélectionne, met à jour et supprime - `:memory:` le garde hors du système de fichiers :

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

fn main() {
	mut db := sqlite.connect(':memory:')!
	sql db {
		create table User
	}!
	alice := User{ name: 'Alice', email: 'alice@example.com' }
	bob := User{ name: 'Bob', email: 'bob@example.com' }
	sql db {
		insert alice into User
	}!
	sql db {
		insert bob into User
	}!

	for u in sql db {
		select from User
	}! {
		println('${u.id} ${u.name} ${u.email}')
	}

	sql db {
		update User set name = 'Alicia' where id == 1
	}!
	one := sql db {
		select from User where id == 1
	}!
	println(one[0].name)

	sql db {
		delete from User where id == 2
	}!
	println(db.q_int('select count(*) from User')!)
}
```
```output
1 Alice alice@example.com
2 Bob bob@example.com
Alicia
1
```

Trois règles à graver :
- L'expression `sql db { ... }` renvoie un résultat ; `!` propage l'erreur, `or { ... }` la gère.
- `insert` prend une variable, pas un littéral de struct. Affectez d'abord.
- `db.q_int('select ...')` atteint la trappe SQL brute quand l'ORM ne suffit pas. Elle renvoie aussi un résultat.

## La couche web

Veb est couvert au [Chapitre 15](ch15-veb-web-framework.md) ; la version courte est une struct `Context` qui imbrique `veb.Context`, une struct `App` qui porte l'état partagé, et des méthodes annotées d'attributs de route :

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

`veb.run` démarre le serveur et ne rend jamais la main, c'est pourquoi ces blocs sont marqués `v no_run` : `v -check` les compile quand même, mais en exécuter un bloquerait pour toujours.

L'argument de contexte doit être `mut` - les méthodes de réponse écrivent à travers lui - et le gestionnaire renvoie `veb.Result`, ce que produisent `ctx.text`, `ctx.json` et compagnie.

## Les assembler

`App` possède le descripteur de base de données, donc chaque gestionnaire peut l'utiliser :

```v no_run
import veb
import db.sqlite

pub struct Context {
	veb.Context
}

pub struct App {
mut:
	db sqlite.DB
}

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

@['/hello/:name']
fn (mut app App) hello(mut ctx Context, name string) veb.Result {
	return ctx.text('Hello, ${name}!')
}

@['/users']
fn (mut app App) users(mut ctx Context) veb.Result {
	users := sql app.db {
		select from User
	} or { []User{} }
	return ctx.json(users)
}

@['/users'; post]
fn (mut app App) create_user(mut ctx Context) veb.Result {
	name := ctx.form['name']
	if name == '' {
		return ctx.request_error('name is required')
	}
	user := User{ name: name }
	sql app.db {
		insert user into User
	} or { return ctx.server_error(err.msg()) }
	return ctx.redirect('/users', typ: .see_other)
}

fn main() {
	mut app := &App{
		db: sqlite.connect('app.db')!
	}
	sql app.db {
		create table User
	} or { panic(err) }
	veb.run[App, Context](mut app, 8080)
}
```

Lisez les pièces dans l'ordre :

- `db: sqlite.connect('app.db')!` ouvre le fichier, le créant au besoin. Dans `main`, une erreur est fatale, donc `!` est acceptable ; dans un gestionnaire, il ne l'est pas.
- `create table User` s'exécute une fois au démarrage ; la relancer sur une base existante est sans danger, donc un redémarrage n'a pas besoin d'un fichier neuf. Les vraies applications font grandir une étape de migration ici, mais c'est suffisant pour le projet.
- Un paramètre de chemin arrive comme un argument de fonction normal : `:name` devient `name string`.
- `ctx.form['name']` lit le champ du corps POST. Une valeur vide reçoit une réponse 400 de `ctx.request_error` au lieu d'une ligne en base.
- `ctx.redirect('/users', typ: .see_other)` répond avec un 303, donc le navigateur transforme le POST en GET de la liste.

Avec le serveur en marche, les routes répondent ainsi :

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```

## Pour aller plus loin

**Le JSON, c'est la struct.** `ctx.json(users)` sérialise la tranche `[]User` avec les noms de champs comme clés, donc une struct dessinée pour l'API est la documentation de l'API.

**Les chaînes de requête sont une map.** `ctx.query` contient les paramètres d'URL - `/search?q=v` donne `ctx.query['q'] == 'v'` - tandis que `ctx.form` contient le corps de la requête. N'allez pas chercher `form` sur un GET.

**Les erreurs sont des réponses.** `ctx.request_error(msg)` envoie un 400, `ctx.server_error(msg)` un 500, et les deux renvoient `veb.Result` pour qu'un gestionnaire puisse les `return`. Un gestionnaire qui renvoie `ctx.text` répond 200 par défaut.

**Une connexion, beaucoup de requêtes.** `App` est partagé par chaque requête, et `sqlite.DB` est un descripteur. Ouvrez-le une fois dans `main` au lieu de par requête, et gardez les écritures courtes - SQLite n'autorise qu'un écrivain à la fois.

**Le SQL brut est un outil tranchant.** L'ORM paramètre les valeurs. Construire une requête par concaténation avec l'entrée utilisateur - `db.exec("select * from User where name = '${name}'")` - est comment l'injection SQL arrive ; gardez les données utilisateur hors du texte SQL.

**Servir du HTML et des fichiers.** `ctx.html('<h1>Users</h1>')` envoie du HTML directement. Pour de vraies pages, Veb prend en charge les templates V avec `$tmpl`, couverts au Chapitre 15. Un répertoire de CSS et d'images peut être monté avec `app.mount_static_folder_at(dir, '/assets')`.

**Le déployer.** Un serveur web V est un binaire unique. Compilez-le avec `-prod`, placez `app.db` sur un volume persistant, et lisez le [Chapitre 21](ch21-cross-compilation-and-deployment.md) pour les conteneurs et les compilations croisées.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | Erreur de compilation : `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | Erreur de compilation : `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` puis `insert u into User` |
| Ignorer un résultat `sqlite` | Erreur de compilation : l'appel renvoie un résultat qui doit être géré | Ajoutez `!` ou `or { ... }` |
| Oublier `create table` | Panique V : `no such table: user` | Créez le schéma au démarrage |
| Lire `ctx.form` sur un GET | Aucune donnée de formulaire n'est définie | Utilisez `ctx.query` pour l'URL |
| Ouvrir une base par requête | Une connexion par requête, sans état partagé | Un `sqlite.DB` dans `App` |
| Construire du SQL avec l'entrée utilisateur | Injection SQL | Utilisez l'ORM, ou des paramètres |

## Référence

| Pièce | Forme |
|---|---|
| Route | `@['/path']` au-dessus d'une méthode |
| Route avec méthode | `@['/path'; post]` |
| Paramètre de chemin | `@['/users/:id']`, argument du gestionnaire `id string` |
| Application | `veb.run[App, Context](mut app, port)` |
| Texte / HTML / JSON | `ctx.text(s)`, `ctx.html(s)`, `ctx.json(v)` |
| Erreurs | `ctx.request_error(msg)`, `ctx.server_error(msg)` |
| Redirection | `ctx.redirect(url, typ: .see_other)` |
| Formulaire / requête | `ctx.form['name']`, `ctx.query['q']` |
| Table | `struct User { id int @[primary; sql: serial] ... }` |
| Bloc SQL | `sql db { select from User where id == 1 }!` |
| SQL brut | `db.exec(sql)!`, `db.q_int(sql)!` |

## Exercices

1. Ajoutez `GET /users/:id` qui renvoie un utilisateur en JSON, et 404 quand l'id n'existe pas.
2. Ajoutez un champ de formulaire `email` à la route de création, et rejetez une adresse sans `@` avec `ctx.request_error`.
3. Rendez la liste des utilisateurs en table HTML avec `ctx.html`, et liez le point d'accès JSON depuis la page.

Vous avez maintenant construit un vrai programme V full-stack : une couche base de données typée, un serveur web et une API. Les deux chapitres suivants finissent le chemin - construire des binaires pour d'autres machines, et les rendre rapides.
