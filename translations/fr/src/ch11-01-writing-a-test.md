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
