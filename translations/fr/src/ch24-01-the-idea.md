# The Idea

Les tests montrent qu'une propriété tient pour les cas essayés. La vérification formelle montre qu'elle tient pour **chaque** exécution, en raisonnant sur le programme comme objet mathématique. Les ingrédients habituels sont une spécification (préconditions, postconditions, invariants), un modèle de la sémantique du programme, et un outil qui prouve que la spécification découle - un vérificateur de types, un model checker, un solveur SMT ou un assistant de preuve.

## Où en est V

V n'a **aucun vérificateur formel** : pas de contrats `requires`/`ensures`, pas d'invariants de boucle, pas d'intégration SMT, pas d'assistant de preuve. Ce qu'il a, c'est un ensemble de vérifications qui éliminent des classes entières de bugs à la compilation - une vérification légère obtenue sans écrire de preuve :

| Garantie | Mécanisme |
|---|---|
| Chaque valeur a un type | Typage statique, pas de conversions implicites |
| Pas de déréférencement null | Options `?T` |
| Les échecs sont gérés | Résultats `!T` |
| Les ensembles fermés sont traités | Types somme et `match` exhaustif |
| Pas d'usage après déplacement (optionnel) | `-ownership` |
| Le code spécifique au type est valide | `$if` avec `$compile_error` |
| Invariants aux frontières | `assert` et tests |
