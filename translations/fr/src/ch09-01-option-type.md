# Type Option

Une option est une valeur qui peut être absente : `?T` est soit un `T`, soit `none`. V n'a pas de `null`, donc « il n'y a rien ici » est un type que le compilateur vous force à gérer. Une recherche dans une map qui rate ou une recherche qui ne trouve rien renvoie une option.

## Les bases

Une fonction renvoyant `?T` renvoie soit une valeur, soit `none` :

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { -1 })
    println(half(7) or { -1 })
    println(half(10))
}
```
```output
5
-1
Option(5)
```

Le bloc `or` ne s'exécute que quand le résultat est `none`, et sa dernière expression est le repli. Afficher une option directement montre son enveloppe : `Option(5)`.

## Fabriquer une option

N'importe quelle expression peut devenir une option par transtypage, et plusieurs opérations standard en renvoient déjà une - une recherche dans une map, par exemple :

```v
fn main() {
    a := ?int(42)
    b := ?int(none)
    println(a or { 0 })
    println(b or { 8080 })
    m := {
        'v': 1
    }
    println(m['v'] or { 0 })
    println(m['missing'] or { 0 })
}
```
```output
42
8080
1
0
```

Un champ de struct peut aussi être optionnel, ce qui est la façon dont une config exprime « non défini » :

```v
struct Config {
mut:
    port ?int
}

fn main() {
    mut c := Config{}
    println(c.port or { 80 })
    c.port = 8080
    println(c.port or { 80 })
    c.port = none
    println(c.port or { 80 })
}
```
```output
80
8080
80
```

## Déballer

Quatre formes couvrent la plupart du code. La première est une valeur par défaut :

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { 0 })
    println(half(8) or { panic('no half') })
}
```
```output
5
4
```

La deuxième quitte la fonction - `or { return }` dans `main`, `or { return none }` dans une autre fonction option :

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn quarter(n int) ?int {
    h := half(n) or { return none }
    return h / 2
}

fn main() {
    println(quarter(8) or { -1 })
    println(quarter(7) or { -1 })
}
```
```output
2
-1
```

La troisième est la garde `if`, qui ne déballe que dans sa branche de succès :

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    if x := half(10) {
        println('half is ${x}')
    } else {
        println('no half')
    }
    if x := half(7) {
        println('half is ${x}')
    } else {
        println('no half')
    }
}
```
```output
half is 5
no half
```

La quatrième propage `none` à l'appelant avec `?` :

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

`?` n'est autorisé que dans une fonction qui renvoie elle-même une option.

## Pour aller plus loin

**`or` doit produire le type de la valeur, ou quitter.** `x or { none }` est une erreur de compilation : le bloc doit fournir un `int`, pas `none`. Écrivez `or { return none }` quand vous voulez propager.

**Une option n'est pas un booléen.** `if x` où `x` est `?int` échoue avec « non-bool type `?int` used as if condition ». Utilisez `if x != none`, une garde `if`, ou `or`.

**`if x != none` ne déballe qu'à l'intérieur de la branche.** Dehors, `x` est de nouveau une option :

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    if x != none {
        println(x + 1)
    }
    println(x)
}
```
```output
6
Option(5)
```

La première ligne affiche `6` ; la seconde affiche `Option(5)`, parce que la vérification n'a pas changé la variable.

**`match` ne déballe pas non plus.** Une branche `none` fonctionne, mais la branche `else` reçoit encore l'option :

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    match x {
        none { println('none') }
        else { println('some ${x}') }
    }
}
```
```output
some Option(5)
```

Il affiche `some Option(5)`. Préférez `or` ou la garde `if` quand vous voulez la valeur déballée.

**Les options se comparent par valeur.** `==` et `!=` fonctionnent entre deux options du même type, et contre `none` :

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    a := half(10)
    b := half(10)
    c := half(8)
    println(a == b)
    println(a == c)
    println(a == none)
}
```
```output
true
false
false
```

**`?` et `!` ne sont pas interchangeables.** `?` ne propage qu'une option ; sur un appel résultat il est déprécié (« propagating a Result like an Option is deprecated, use `r(n)!` »). `!` sur un appel option est une erreur de compilation.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `x := f()` quand `f` renvoie `?T` | Erreur de compilation : l'appel doit avoir un bloc `or` ou `?` | Ajoutez `or { ... }` ou propagez |
| `if x` où `x` est `?int` | Erreur de compilation : type non booléen | `if x != none` ou une garde `if` |
| `or { none }` | Erreur de compilation : le bloc doit fournir un `T` | `or { return none }` |
| `f()!` sur une fonction option | Erreur de compilation : `!` propage les Results | `f()?` ou `or` |
| `r()?` sur une fonction résultat | Erreur de dépréciation | `r()!` |
| Utiliser `x` comme `int` après `if x != none` | C'est toujours une option | Gardez l'usage dans la branche |
| Croire que le `else` de `match` déballe | Il contient toujours l'option | Utilisez `or` ou une garde |

## Référence

| Forme | Signification |
|---|---|
| `?T` | Un `T` ou `none` |
| `none` | La valeur absente |
| `?int(x)` | Une valeur option explicite |
| `x or { fallback }` | Déballe, ou utilise le repli |
| `x or { return none }` | Déballe, ou propage |
| `x or { panic('message') }` | Déballe, ou avorte |
| `x?` | Propage `none` (l'appelant renvoie `?T`) |
| `if x := f() { } else { }` | Déballe dans la branche de succès |
| `if x != none { }` | Vérifie, déballé dans la branche |
| `m[key]` | Une recherche de map, déjà une option |
| `x == y`, `x == none` | Égalité d'options |

## Exercices

1. Écrivez `first_even(items []int) ?int` qui renvoie le premier nombre pair, ou `none`. Appelez-la avec une valeur par défaut et avec la propagation `?`.
2. Donnez à une struct un champ optionnel. Lisez-le avec `or`, affectez `none`, relisez-le, et expliquez les deux sorties.
3. Appelez une fonction `?int` depuis une fonction `!int`. Lisez l'erreur, puis corrigez avec un bloc `or` qui renvoie une erreur.

## Suivant

[Type Result](ch09-02-result-type.md)
