# Chapitre 11 : Fonctionnalités fonctionnelles

V n'est pas un langage fonctionnel, mais il emprunte les pièces qui rendent le code plus court : les fonctions sont des valeurs, elles peuvent être passées à d'autres fonctions, et elles peuvent porter des variables de la portée où elles ont été écrites.

## Dans ce chapitre

- [Fonctions comme valeurs](ch11-01-functions-as-values.md)
- [Closures](ch11-02-closures.md)
- [Méthodes de tableau et tri](ch11-03-array-methods-and-sorting.md)
- [Types de fonction](ch11-04-function-types.md)
- [Fonctions et closures](ch11-05-by-example-functions-and-closures.md)

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Utiliser une variable externe sans la lister | Erreur de compilation : must be explicitly listed as inherited variable | Écrivez `fn [x] () { ... }` |
| Croire qu'une capture réécrit la variable | La variable externe est inchangée | Renvoyez la valeur, ou capturez un conteneur partagé |
| Appeler `nums.reduce(...)` | Fonction inconnue | Utilisez une boucle |
| Un comparateur prenant `int` au lieu de `&int` | Types incompatibles | Utilisez `fn (a &int, b &int) int` |

## Référence

| Forme | Signification |
|---|---|
| `fn (int) int` | Un type de fonction |
| `fn (x int) int { ... }` | Une fonction anonyme |
| `fn [x, mut y] () { ... }` | Une fermeture avec captures |
| `arr.map(fn (x T) U { ... })` | Transforme chaque élément |
| `arr.filter(fn (x T) bool { ... })` | Garde les éléments correspondants |
| `arr.any(...)` / `arr.all(...)` | Un seul / tous correspondent |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | Ordre personnalisé |

## Exercices

1. Écrivez `fn apply_all(xs []int, f fn (int) int) []int` qui applique `f` sur le tableau.
2. Construisez une fermeture compteur et expliquez pourquoi la variable externe ne change pas.
3. Triez un tableau de chaînes par longueur avec `sort_with_compare`.

## Suivant

[Chapitre 12 : Fonctionnalités avancées](ch12-advanced-features.md)
