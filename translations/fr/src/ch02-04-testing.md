# Tests avec v test

Les tests sont de la documentation exécutable : ils montrent ce que le code est censé faire et échouent quand il cesse de le faire. V fournit un lanceur de tests, donc il n'y a rien à installer.

## Votre premier test

Un test vit dans un fichier dont le nom se termine par `_test.v`, à côté du code qu'il teste, et chaque test est une fonction dont le nom commence par `test_` :

```v
fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Lancez-le depuis la racine du projet :

```bash
v test .
```

## Lancer les tests

| Commande | Exécute |
|---|---|
| `v test .` | Tous les fichiers `_test.v` sous le répertoire courant |
| `v test path/` | Tous les tests de cet arbre de répertoires |
| `v path/add_test.v` | Un seul fichier de test directement (comment reproduire un échec isolé) |

## Lire un échec

Quand une assertion échoue, V affiche le fichier, la ligne, la fonction, l'expression et les deux côtés :

```text
FAIL  [2/2] ... add_test.v
add_test.v:7: fn test_add
   > assert add(-1, 1) == 1
     Left value (len: 1): `0`
    Right value (len: 1): `1`
```

La valeur de gauche est ce que l'expression a produit (`0`) ; celle de droite est ce que le test attendait (`1`). La correction est soit dans le code, soit dans l'attente - ici le test était faux : `-1 + 1` vaut `0`.

## Une exécution réussie

```text
---- Testing... ----------------------------------------------------------------
OK      76.210 ms .../add_test.v
--------------------------------------------------------------------------------
Summary for all V _test.v files: 1 passed, 1 total. Elapsed time: 794 ms, on 1 job.
```

Les durées changent à chaque exécution ; la ligne de résumé - `1 passed, 1 total` - est ce qui compte.

## Comment les tests sont trouvés

- Le fichier doit se terminer par `_test.v`.
- La fonction doit commencer par `test_` et ne prendre aucun argument.
- Les fichiers de test appartiennent au même module que le code à côté d'eux, donc les fonctions auxiliaires sont appelables directement, sans imports.

## Assertions

`assert` est le cœur d'un test : il vérifie une expression et interrompt le test avec un rapport quand elle est fausse.

```v
fn test_strings() {
    s := 'V book'
    assert s.contains('book')
    assert s.len == 6
}
```

Tout ce qui est `bool` peut être asserté : comparaisons, appartenance (`x in arr`), vérifications de type `is`, appels de fonctions renvoyant `bool`.

## Pour aller plus loin

- Les tests s'exécutent en parallèle par défaut, donc ils ne doivent pas dépendre de leur ordre ni de fichiers partagés.
- Un test qui renvoie `!` ou `?` peut propager les erreurs au lieu de les asserter.
- Le chapitre complet - couverture, benchmarks, attributs d'assert, organisation de projet - est [Chapitre 11 : Tests](ch11-testing.md).

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Fonction nommée `add_test()` | Jamais découverte comme test | Nommez-la `test_add()` |
| Fichier nommé `tests.v` | Ignoré | Renommez en `tests_test.v` |
| Fonction de test avec paramètres | Non exécutée | Ne prenez aucun argument |
| Écrire `assert x = 1` | Affectation, pas comparaison | Utilisez `==` |

## Exercices

1. Écrivez un `div(a int, b int) int` et un test pour lui, y compris ce qui se passe quand `b` vaut 0.
2. Cassez une assertion exprès et lisez le rapport d'échec.
3. Testez une fonction qui renvoie `?int` : assertez `none` et une vraie valeur.

## Suivant

[Chapitre 3 : Concepts courants](ch03-common-concepts.md)
