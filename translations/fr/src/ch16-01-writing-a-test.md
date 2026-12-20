# Écrire un test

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

