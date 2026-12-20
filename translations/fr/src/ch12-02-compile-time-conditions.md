# Conditions à la compilation

`$if` est un `if` que le compilateur évalue et retire. La branche fausse n'est pas compilée du tout, donc elle peut même contenir du code qui n'existe que sur une autre plateforme.

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug` est le drapeau posé par `v -g`. `custom ?` est un drapeau à vous : le `?` signifie « `-d custom` a-t-il été passé ? », donc `v -d custom run main.v` bascule cette branche. La même forme fonctionne pour les drapeaux intégrés - `$if windows`, `$if x64`, `$if prealloc`, `$if ownership` - et la liste complète est dans la section de référence.
## `$if` dans du code générique

Dans une fonction générique, le paramètre de type `T` est connu à la compilation, donc `$if T is ...` permet à une fonction d'avoir un corps différent par type - sans interface, sans vérification de type à l'exécution :

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

## Lire les valeurs de `-d` avec `$d`

Un drapeau `-d` peut porter une valeur, et `$d('name', default)` la lit à la compilation. Le type suit la valeur par défaut :

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` affiche `level = 3` ; sans le drapeau, la valeur par défaut est utilisée.

