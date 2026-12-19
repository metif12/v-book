# Chapitre 24 : Vérification formelle et V

## In this chapter

- [The Idea](ch24-01-the-idea.md)
- [Types and Exhaustiveness](ch24-02-types-and-exhaustiveness.md)
- [Guards and Invariants](ch24-03-guards-and-invariants.md)
- [Designing for Verification](ch24-04-designing-for-verification.md)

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

[Annexe A : Mots-clés](appendix-a-keywords.md)
