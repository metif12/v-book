# Variables et mutabilité

Une variable est un nom pour une valeur. V vous donne par défaut un seul genre de variable : immuable. Si un nom doit pointer plus tard vers une nouvelle valeur, vous le dites avec `mut`. Cette règle unique - immuable sauf mention contraire - est l'habitude que le langage demande, et le compilateur l'impose.

## Les bases

`:=` déclare une variable et lui donne sa première valeur. Le type est inféré à partir de cette valeur :

```v
fn main() {
    name := 'V'
    println(name)
}
```
```output
V
```

`name` est un `string`, parce que `'V'` est une chaîne littérale.

## Immuable par défaut

Tenter de la modifier est une erreur de compilation :

```v ignore
fn main() {
    name := 'V'
    name = 'Go' // error: `name` is immutable, declare it with `mut` to make it mutable
}
```

Le message nomme la variable et la correction. Ajoutez `mut` et l'affectation est autorisée :

```v
fn main() {
    mut name := 'V'
    name = 'Go'
    println(name)
}
```
```output
Go
```

`mut` n'est pas un type - `name` reste un `string`. C'est une permission vérifiée à la compilation, et elle ne coûte rien à l'exécution.

## Compteurs et affectation composée

```v
fn main() {
    mut count := 0
    count = count + 1
    count++        // the same as count += 1
    count += 10
    println(count)
}
```
```output
12
```

## Déclaration et affectation sont différentes

`:=` déclare un nom ; `=` affecte une nouvelle valeur à un nom qui existe déjà. Déclarer deux fois le même nom est une erreur, et V ne laisse pas non plus un bloc interne masquer un nom externe :

```v ignore
fn main() {
    x := 1
    x := 2 // error: redefinition of `x`
}
```

```v ignore
fn main() {
    x := 1
    if x > 0 {
        x := 2 // error: redefinition of `x`
    }
}
```

Utilisez un autre nom, ou affectez avec `=` :

```v
fn main() {
    x := 1
    if x > 0 {
        y := 2
        println(y)
    }
    println(x)
}
```
```output
2
1
```

## Plusieurs variables à la fois

`:=` et `=` fonctionnent tous deux sur plusieurs noms, ce qui rend un échange tenant en une ligne. Chaque nom qui changera a besoin de son propre `mut` :

```v
fn main() {
    mut a, mut b := 1, 2
    println('${a} ${b}')
    a, b = b, a
    println('${a} ${b}')
}
```
```output
1 2
2 1
```

## Écarter une valeur

`_` est l'identifiant blanc : il accepte une valeur dont vous n'avez pas besoin, le plus souvent l'une de plusieurs valeurs de retour.

```v
fn min_max(a int, b int) (int, int) {
    if a < b {
        return a, b
    }
    return b, a
}

fn main() {
    _, high := min_max(3, 7)
    println(high)
}
```
```output
7
```

## Inférence et conversion explicite

Les littéraux ont un type par défaut : `42` est `int`, `3.14` est `f64`, `'hi'` est `string`, `true` est `bool`. V ne convertit jamais implicitement entre eux - quand vous avez besoin d'un autre type, convertissez explicitement :

```v
fn main() {
    a := 42        // int
    b := f64(a)    // explicit conversion
    c := int(3.9)  // 3: conversion truncates
    println('${a} ${b} ${c}')
}
```
```output
42 42.0 3
```

`int` est le mot machine : 8 octets sur une compilation 64 bits, 4 sur une 32 bits. Voir [Types de données](ch03-02-data-types.md) pour tous les types primitifs.

## Constantes

`const` nomme une valeur fixée à la compilation. Les constantes sont déclarées hors des fonctions et ne sont jamais mutables :

```v
const max_players = 8
const greeting = 'hello'

fn main() {
    println('${greeting}, up to ${max_players} players')
}
```
```output
hello, up to 8 players
```

## Pour aller plus loin : ce que contient une variable

L'affectation se comporte différemment selon deux groupes de types :

- **Types valeur** - `int`, `f64`, `bool`, `rune`, structs, tableaux à taille fixe : `b := a` copie la valeur. Modifier `b` ne peut pas modifier `a`.
- **Types apparentés à des références** - `string`, tableaux, maps, canaux : la variable est un petit en-tête pointant vers des données partagées. `b := a` copie l'en-tête, pas les données, donc les deux noms voient le même tampon. Utilisez `.clone()` pour une copie indépendante.

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a          // the same buffer
    b[0] = 99
    println(a)          // [99, 2, 3]
    mut c := a.clone()  // an independent copy
    c[1] = 7
    println(a)          // [99, 2, 3]
    println(c)          // [99, 7, 3]
}
```
```output
[99, 2, 3]
[99, 2, 3]
[99, 7, 3]
```

Cela compte quand un tableau est passé à une fonction ou stocké dans une struct. Le tableau complet, y compris quand V copie et quand il partage, est dans [Chapitre 4 : Propriété et mémoire](ch04-ownership-and-memory.md).

Une variable inutilisée n'est qu'un avertissement, mais l'avertissement vaut la peine d'être corrigé - il s'agit généralement d'une faute de frappe :

```v
fn main() {
    unused := 1
}
```

Une dernière chose qui surprend les gens venant d'autres langages : le dépassement d'entier fait un rebouclage silencieux au lieu de paniquer. Le maximum d'un `i64` plus un est le minimum d'un `i64`.

## Erreurs courantes

| Erreur | Ce que dit le compilateur | Correction |
|---|---|---|
| Affecter à une variable non `mut` | `` `x` is immutable, declare it with `mut` to make it mutable `` | Écrivez `mut x := ...` |
| Déclarer deux fois un nom | `` redefinition of `x` `` | Affectez avec `=`, ou choisissez un nouveau nom |
| Mélanger `int` et `f64` | Une erreur de types incompatibles | Convertissez explicitement : `f64(n)` |
| Croire que `:=` réaffecte | `` redefinition of `x` `` | Utilisez `=` |

## Exercices

1. Déclarez `mut score := 10`, ajoutez 5, doublez-le, puis affichez-le.
2. Échangez deux nombres en une seule instruction sans troisième variable.
3. Prédisez ce qu'affiche `println(int(2.9))`, puis vérifiez.

## Suivant

[Types de données](ch03-02-data-types.md)
