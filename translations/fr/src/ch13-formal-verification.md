# Chapitre 13 : Vérification formelle et V

## Dans ce chapitre

- [L'idée](ch13-01-the-idea.md)
- [Types et exhaustivité](ch13-02-types-and-exhaustiveness.md)
- [Gardes et invariants](ch13-03-guards-and-invariants.md)
- [Concevoir pour la vérification](ch13-04-designing-for-verification.md)

## Référence

| Vous voulez | V vous donne |
|---|---|
| Une propriété pour toutes les valeurs d'un enum | Un `match` exhaustif |
| Pas de crash null | `?T` |
| Des erreurs gérées | `!T` |
| Une précondition à la compilation | `$if` + `$compile_error` |
| Un invariant à l'exécution | `assert` |
| Un déplacement vérifié statiquement | `-ownership` |
| Une course trouvée pendant les tests | `-race` |

## Exercices

1. Écrivez un `match` sur un enum de trois formes et ajoutez une quatrième variante - lisez l'erreur du compilateur.
2. Écrivez une fonction générique dont la branche `$else` appelle `$compile_error`, et essayez de l'instancier avec `bool`.
3. Ajoutez un `assert` à une fonction qui calcule un maximum, et expliquez quelle entrée le casserait.

## Suivant

[Chapitre 14 : Concurrence](ch14-concurrency.md)
