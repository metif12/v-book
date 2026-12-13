# Chapitre 11 : Tests

Le framework de test de V est intégré : un fichier `_test.v`, des fonctions qui commencent par `test_`, et une commande. Il n'y a pas de lanceur de tests à installer, pas de bibliothèque d'assertions à choisir, et pas de doubles de test à câbler.

## La forme d'un test

Un test vit dans un fichier dont le nom se termine par `_test.v`, dans une fonction dont le nom commence par `test_` :

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Lancez le fichier, ou le répertoire :

```bash
v math_test.v
v test .
```

Un fichier `_test.v` est compilé comme son propre programme, donc il n'affecte pas du tout la compilation normale. `v test .` parcourt l'arbre de répertoires et exécute chaque fichier `_test.v` en dessous.

## Ce qu'affiche un assert

Un `assert` vérifie que son expression est vraie, et quand elle échoue le programme avorte. Les valeurs de chaque côté d'une comparaison sont affichées, donc une valeur inattendue se nomme elle-même :

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

Cela passe. Un assert qui échoue rapporte l'expression, les deux valeurs et votre message. Pour `assert i < 1, 'assertion failed for i: ${i}'` avec `i = 1` :

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

Le message est n'importe quelle expression de chaîne, donc il peut interpoler la variable de boucle.

## Les fichiers de test en détail

Un fichier de test déclare généralement le même module que le code testé, pour pouvoir appeler des fonctions privées :

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

Deux fonctions s'exécutent autour de toute la suite : `testsuite_begin` avant le premier test et `testsuite_end` après le dernier - l'endroit pour ouvrir une fixture partagée et la refermer.

Une fonction de test peut renvoyer une erreur. Si l'erreur sort de la fonction, le test échoue, ce qui permet de tester le chemin d'échec sans asserter sur le type de l'erreur :

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

Un dossier nommé `testdata` à côté de vos fichiers `_test.v` est ignoré par le lanceur de tests, donc il peut contenir des fixtures : des fichiers texte à analyser, des sources V volontairement cassées, et tout ce qu'un test a besoin de lire. `@VEXE` contient le chemin du compilateur, donc un test peut localiser la chaîne d'outils sous laquelle il tourne :

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## Lancer un sous-ensemble

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` prend une liste séparée par des virgules de motifs glob. Sans joker, un motif correspond exactement à un nom de test ; `test_add*` correspond à `test_add` et `test_add_negative`. Un fichier `_test.v` sans fonction correspondante est entièrement ignoré.

`-stats` rapporte chaque test par son nom, son temps, et le nombre d'assertions exécutées :

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```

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
