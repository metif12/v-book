# Chapitre 13 : Fonctionnalités fonctionnelles

V n'est pas un langage fonctionnel, mais il emprunte les pièces qui rendent le code plus court : les fonctions sont des valeurs, elles peuvent être passées à d'autres fonctions, et elles peuvent porter des variables de la portée où elles ont été écrites.

## Les fonctions sont des valeurs

Un type de fonction s'écrit comme sa signature - `fn (int) int` est « une fonction prenant un `int` et renvoyant un `int` » :

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## Fonctions anonymes

Un littéral de fonction n'a pas de nom :

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```

## Les fermetures capturent des copies

Une fermeture est une fonction qui utilise des variables de l'extérieur. V exige qu'elles soient listées entre crochets après `fn` :

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

La capture est une **copie**. `inc` possède son propre `count` et l'incrémente, c'est pourquoi elle affiche 1 puis 2 - tandis que `count` dans `main` vaut toujours 0. Capturer ne partage pas l'état en retour.

Une fermeture renvoyée garde sa copie capturée en vie :

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```

## Méthodes de tableau

Les tableaux acceptent des fonctions, ce qui couvre l'essentiel de ce que vous écririez autrement comme une boucle :

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    doubled := nums.map(fn (x int) int {
        return x * 2
    })
    println(doubled)
    evens := nums.filter(fn (x int) bool {
        return x % 2 == 0
    })
    println(evens)
    println(nums.any(fn (x int) bool {
        return x > 4
    }))
    println(nums.all(fn (x int) bool {
        return x > 0
    }))
}
```
```output
[2, 4, 6, 8, 10]
[2, 4]
true
true
```

## Trier avec un comparateur

`sort()` ordonne les éléments comparables ; `sort_with_compare` vous laisse décider. Le comparateur reçoit des pointeurs et renvoie négatif, zéro ou positif :

```v
fn main() {
    mut nums := [3, 1, 2]
    nums.sort()
    println(nums)
    nums.sort_with_compare(fn (a &int, b &int) int {
        return *b - *a
    })
    println(nums)
}
```
```output
[1, 2, 3]
[3, 2, 1]
```

## Pour aller plus loin

- Il n'y a pas de `reduce` sur les tableaux - utilisez une boucle ou votre propre auxiliaire.
- La liste de capture est obligatoire : utiliser une variable externe sans la lister est une erreur de compilation.
- Les captures sont des copies, donc pour partager l'état, capturez quelque chose d'apparenté à une référence (un tableau ou une map) ou utilisez une struct avec des méthodes.
- Les types de fonction servent de paramètres, de champs de struct et de types de retour - c'est ainsi que se construisent les callbacks.
- Les valeurs capturées d'une fermeture vivent aussi longtemps que la fermeture elle-même, même après le retour de la fonction qui l'a créée.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Utiliser une variable externe sans la lister | Erreur de compilation : must be explicitly listed as inherited variable | Écrivez `fn [x] () { ... }` |
| Croire qu'une capture réécrit la variable | La variable externe est inchangée | Renvoyez la valeur, ou capturez un conteneur partagé |
| Appeler `nums.reduce(...)` | Fonction inconnue | Utilisez une boucle |
| Un comparateur prenant `int` au lieu de `&int` | Types incompatibles | Utilisez `fn (a &int, b &int) int` |

## Référence

| Forme | Signification |
|---|---|
| `fn (int) int` | Un type de fonction |
| `fn (x int) int { ... }` | Une fonction anonyme |
| `fn [x, mut y] () { ... }` | Une fermeture avec captures |
| `arr.map(fn (x T) U { ... })` | Transforme chaque élément |
| `arr.filter(fn (x T) bool { ... })` | Garde les éléments correspondants |
| `arr.any(...)` / `arr.all(...)` | Un seul / tous correspondent |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | Ordre personnalisé |

## Exercices

1. Écrivez `fn apply_all(xs []int, f fn (int) int) []int` qui applique `f` sur le tableau.
2. Construisez une fermeture compteur et expliquez pourquoi la variable externe ne change pas.
3. Triez un tableau de chaînes par longueur avec `sort_with_compare`.

## Suivant

[Chapitre 14 : Concurrence](ch14-concurrency.md)
