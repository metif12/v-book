# Chapitre 23 : ORM et bases de données

La plupart des programmes finissent par stocker quelque chose : un utilisateur, une commande, une note. La réponse habituelle est une base de données relationnelle, et V embarque un ORM (object-relational mapping) qui permet d'écrire des requêtes en V lui-même.

L'ORM est en **état alpha** : il fonctionne, mais attendez-vous à ce qu'il change.

## Dans ce chapitre

- [Premiers pas](ch23-01-getting-started.md)
- [Modèles et un exemple complet](ch23-02-models-and-a-complete-example.md)
- [Lire les résultats et les requêtes](ch23-03-reading-results-and-queries.md)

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
