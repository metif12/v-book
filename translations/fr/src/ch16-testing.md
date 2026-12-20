# Chapitre 16 : Tests

Le framework de test de V est intégré : un fichier `_test.v`, des fonctions qui commencent par `test_`, et une commande. Il n'y a pas de lanceur de tests à installer, pas de bibliothèque d'assertions à choisir, et pas de doubles de test à câbler.

## Dans ce chapitre

- [Écrire un test](ch16-01-writing-a-test.md)
- [Fichiers de test et exécution](ch16-02-test-files-and-running-tests.md)

## Pour aller plus loin

**Les asserts peuvent continuer.** Pendant le prototypage, un assert qui avorte cache tout ce qui suit le premier échec. Ajoutez `@[assert_continues]` à la fonction et chaque assert en échec s'affiche et la fonction continue :

```v
@[assert_continues]
fn check(values []int) {
    assert values.len > 2
    assert values[0] == 1
}

fn main() {
    check([1, 2, 3])
    println('all checks done')
}
```
```output
all checks done
```

Une exécution en échec rapporte chaque assert au lieu de s'arrêter au premier :

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

L'attribut fonctionne aussi dans les fonctions de test : un test en échec qui le porte rapporte chaque assert raté, pas seulement le premier.

**Les asserts disparaissent des compilations de production.** Chaque `assert` est retiré quand le programme est compilé avec `-prod`. Les asserts documentent un invariant pendant le développement ; ce n'est pas une couche de validation. Un programme qui s'appuie sur un assert pour rejeter une mauvaise entrée n'a pas cette vérification en production.

**`-stats` compte les assertions par test.** Le compte du rapport est le nombre d'asserts exécutés dans cette fonction, ce qui est un moyen rapide de repérer un test qui sort tôt.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Fichier non nommé `_test.v` | `v test` l'ignore | Renommez en `name_test.v` |
| Fonction non nommée `test_` | Elle n'est pas exécutée | Préfixez par `test_` |
| `v -assert continues` | Option inconnue | Utilisez `@[assert_continues]` |
| Compter sur un assert en production | `-prod` le retire | Validez explicitement |
| Un test qui renvoie une erreur par accident | Le test échoue avec « failed propagation » | Gérez-la, ou assertez dessus |
| Un assert sans message | Le rapport n'affiche que l'expression | Ajoutez `, 'context ${x}'` |

## Référence

| Forme | Signification |
|---|---|
| `_test.v` | Le suffixe qui marque un fichier de test |
| `fn test_name()` | Une fonction de test |
| `assert cond, 'message'` | Vérifie, avorte en cas d'échec |
| `@[assert_continues]` | Rapporte chaque échec et continue |
| `testsuite_begin` / `testsuite_end` | S'exécutent avant/après la suite |
| `testdata/` | Dossier de fixtures ignoré par le lanceur |
| `@VEXE` | Chemin du compilateur V |
| `v test .` | Exécute tous les tests sous un répertoire |
| `v test file_test.v` | Exécute un fichier de test |
| `v -stats test .` | Temps par test et compte des assertions |
| `v test . -run-only PAT` | N'exécute que les tests correspondants |
| `-prod` | Retire tous les asserts |

## Exercices

1. Écrivez un fichier `_test.v` pour une fonction écrite plus tôt, avec un test pour le chemin de succès et un pour le chemin d'échec.
2. Marquez une fonction de test `@[assert_continues]`, donnez-lui trois asserts qui échouent tous, et lisez le rapport complet.
3. Ajoutez un dossier `testdata/` avec un fichier de fixture, et lisez-le depuis un test.
