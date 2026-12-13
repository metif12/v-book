# Chapitre 23 : ORM et bases de données

La plupart des programmes finissent par stocker quelque chose : un utilisateur, une commande, une note. La réponse habituelle est une base de données relationnelle, et V embarque un ORM (object-relational mapping) qui permet d'écrire des requêtes en V lui-même.

L'ORM est en **état alpha** : il fonctionne, mais attendez-vous à ce qu'il change.

## Ce que l'ORM vous donne

- Une syntaxe pour plusieurs bases SQL - SQLite, MySQL et Postgres aujourd'hui.
- Des requêtes écrites en V, vérifiées par le compilateur.
- Des requêtes paramétrées, donc l'entrée utilisateur ne peut pas injecter de SQL.
- Des résultats en structs typées - pas d'analyse de lignes à la main.

## Se connecter

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` est parfait pour les exemples et les tests : la base disparaît à la fin du programme. Une vraie application utilise un fichier.

## Une struct est une table

Chaque champ est une colonne, et le nom de la struct est le nom de la table :

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- Un champ nommé `id` d'un type entier doit être le premier champ ; `@[primary; serial]` en fait la clé primaire auto-incrémentée.
- `?string` devient une colonne qui peut être `NULL`.
- `@[table: 'customers']` au-dessus de la struct renomme la table (le défaut est le nom de la struct, sensible à la casse).

## Un exemple complet

```v
import db.sqlite

struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}

db := sqlite.connect(':memory:')!

sql db {
	create table Customer
}!

bob := Customer{
	name: 'Bob'
	nr_orders: 10
	country: 'uk'
}

sql db {
	insert bob into Customer
}!

println('inserted ${bob.name}')

sql db {
	update Customer set nr_orders = nr_orders + 1 where name == 'Bob'
}!

nr := sql db {
	select count from Customer
}!

println('customers: ${nr}')

uk := sql db {
	select from Customer where country == 'uk' && nr_orders > 0 order by id desc limit 10
}!

println('uk customers: ${uk.len}')

for c in uk {
	println('${c.id}: ${c.name}')
}

partial := sql db {
	select id, name from Customer
}!

println(partial)

sql db {
	delete from Customer where name == 'Bob'
}!

after := sql db {
	select from Customer
}!

println('after delete: ${after.len}')
```
```output
inserted Bob
customers: 1
uk customers: 1
1: Bob
[Customer{
    id: 1
    name: 'Bob'
    nr_orders: 0
    country: Option(none)
}]
after delete: 0
```

Chaque bloc `sql db { ... }` est une expression. Ajoutez `!` pour propager une erreur de base de données (ou gérez-la avec `or { ... }`).

## Lire les résultats

- `select from Customer` renvoie `[]Customer` - un tableau typé que vous pouvez parcourir.
- `select count from Customer` renvoie un `int`.
- `select id, name from Customer` renvoie toujours `[]Customer` ; les champs non sélectionnés gardent leurs valeurs zéro.
- Un champ optionnel s'affiche enveloppé dans `Option(...)` - `Option('uk')` pour une valeur définie.

## Référence des requêtes

| Instruction | Exemple |
|---|---|
| Créer une table | `create table Customer` |
| Insérer une ligne | `insert customer into Customer` |
| Mettre à jour | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| Supprimer | `delete from Customer where name == 'Bob'` |
| Tout sélectionner | `select from Customer` |
| Filtrer et trier | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| Compter | `select count from Customer` |
| Quelques colonnes | `select id, name from Customer` |

Les conditions utilisent les opérateurs de V : `==`, `!=`, `<`, `>`, `&&`, `||`.

## Pour aller plus loin

- L'ORM traduit votre bloc en SQL à la compilation : un nom de champ qui n'existe pas sur la struct est une erreur de compilation, pas d'exécution.
- L'ancienne API par appels de fonction (`orm.new_query`, `QueryBuilder`) est dépréciée et sera retirée après le 2027-08-17 ; utilisez la syntaxe `sql db { ... }` pour le nouveau code.
- La référence et la liste des pilotes se trouvent dans `vlib/orm/` et `vlib/db/`.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `insert Customer{...} into Customer` | Erreur de compilation : ORM insert requires a variable | Affectez d'abord la struct à une variable |
| Pas de champ `id` en premier | La table n'a pas de clé primaire utilisable par l'ORM | Commencez par `id int @[primary; serial]` |
| Oublier `!` ou `or` | Erreur de compilation : la requête renvoie un résultat | Ajoutez `!` ou `or { ... }` |
| Traiter un `?string` comme un `string` | C'est une option | Déballez-le avec `or { '' }` ou un match |

## Exercices

1. Modélisez un `Book` avec titre, auteur et année, insérez-en deux et sélectionnez ceux d'après 2000.
2. Ajoutez un champ `?string` et affichez les lignes où il vaut `none`.
3. Mettez à jour une ligne et montrez le changement avec un nouveau select.

## Suivant

[Chapitre 24 : Vérification formelle et V](ch24-formal-verification.md)
