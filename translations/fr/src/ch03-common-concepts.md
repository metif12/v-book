# Chapitre 3 : Concepts courants

C'est le cœur du langage : les concepts que tout programme V utilise. Chaque section est une page complète, donc vous pouvez lire le chapitre dans l'ordre ou sauter à un sujet.

## Ce que vous allez apprendre

- [Variables et mutabilité](ch03-01-variables.md) - `:=`, `mut`, règles de masquage, constantes.
- [Types de données](ch03-02-data-types.md) - entiers, flottants, booléens, chaînes, runes, conversions.
- [Fonctions](ch03-03-functions.md) - paramètres, valeurs de retour, variadiques, fonctions comme valeurs.
- [Commentaires](ch03-04-comments.md) - commentaires de ligne et de bloc.
- [Flux de contrôle](ch03-05-control-flow.md) - `if`, `for`, `match`.
- [Variables et types](ch03-06-by-example-variables-and-types.md)
- [Flux de contrôle](ch03-07-by-example-flow-of-control.md)

## Un avant-goût

Tout ce chapitre tient dans un court programme : une fonction, une boucle, une condition et l'interpolation de chaînes.

```v
fn classify(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n == 0 {
        return 'zero'
    }
    return 'positive'
}

fn main() {
    for n in [-1, 0, 1] {
        println('${n}: ${classify(n)}')
    }
}
```
```output
-1: negative
0: zero
1: positive
```

## Comment lire ce chapitre

- **Nouveau en V :** lisez les pages dans l'ordre. Arrêtez-vous avant une section *Pour aller plus loin* si elle semble lourde et revenez-y plus tard.
- **Vous cherchez une information :** chaque page se termine par des tableaux de référence et un tableau des erreurs - allez directement à ceux-ci.
- **Avancé :** les sections *Pour aller plus loin* couvrent le comportement du compilateur, les cas limites et la performance.

## Résumé

Après ce chapitre, vous saurez lire et écrire de petits programmes V. Le chapitre suivant explique ce qui arrive à leur mémoire.

## Suivant

[Chapitre 4 : Propriété et mémoire](ch04-ownership-and-memory.md)
