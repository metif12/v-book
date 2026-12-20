# Chapitre 20 : Projet final : Application web

Ce chapitre construit une petite application web de bout en bout : un annuaire d'utilisateurs servi par [Veb](ch15-veb-web-framework.md), adossé à SQLite. C'est le projet où routage, JSON, formulaires, base de données et gestion des erreurs se rencontrent dans un même programme - et où les habitudes du reste du livre décident de l'agrément du résultat.

L'application a quatre routes :

- `GET /` - une page de bienvenue
- `GET /hello/:name` - un paramètre de chemin
- `GET /users` - la liste des utilisateurs en JSON
- `POST /users` - créer un utilisateur à partir d'un champ de formulaire

La base de données est un fichier unique, `app.db`, créé au premier lancement.

## Dans ce chapitre

- [Mise en place du projet](ch20-01-project-setup.md)
- [La couche base de données](ch20-02-the-database-layer.md)
- [La couche web](ch20-03-the-web-layer.md)
- [Tout assembler](ch20-04-putting-them-together.md)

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
