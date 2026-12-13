# Tableaux

Les tableaux sont la collection de travail de V. Un tableau est une séquence contiguë et extensible de valeurs d'un même type, écrite `[]T` - et c'est le type que vous utiliserez pour presque chaque liste d'un programme. Cette page couvre le tableau dynamique, le tableau à taille fixe, les tranches, et les méthodes qui les rendent agréables à utiliser.

## Les bases

Un littéral de tableau liste ses éléments entre crochets. `<<` ajoute, `.len` compte, et `[i]` lit un élément :

```v
fn main() {
    mut names := []string{}
    names << 'Ada'
    names << 'Grace'
    println(names)
    println(names.len)
    println(names[0])
}
```
```output
['Ada', 'Grace']
2
Ada
```

Le type peut toujours être écrit en toutes lettres : `[]int`, `[]string`, `[][]f64` (un tableau de tableaux). Le type des éléments est inféré à partir du littéral ou des valeurs que vous ajoutez.

### Créer avec une taille

`[]T{len: n}` crée `n` valeurs zéro, `init:` les remplit, et `cap:` réserve de la place sans changer la longueur :

```v
fn main() {
    zeros := []int{len: 3}
    sevens := []int{len: 3, init: 7}
    roomy := []int{cap: 10}
    println(zeros)
    println(sevens)
    println(roomy.len)
    println(roomy.cap)
}
```
```output
[0, 0, 0]
[7, 7, 7]
0
10
```

### Vérification des bornes

L'indexation est vérifiée. Lire ou écrire au-delà de la fin panique au lieu de toucher ce qui se trouve en mémoire :

```v ignore
fn main() {
    a := [1, 2, 3]
    println(a[3]) // V panic: array.get: index out of range (i,a.len):3, 3
}
```

Cette panique est le but : un indice hors limites est un bug bruyant, pas un bug silencieux.

### Itérer

`for v in a` rend les valeurs, `for i, v in a` rend aussi l'indice, et `for mut v in a` rend une référence mutable vers chaque élément :

```v
fn main() {
    mut nums := [10, 20, 30]
    for n in nums {
        println(n)
    }
    for i, n in nums {
        println('${i}: ${n}')
    }
    for mut n in nums {
        n *= 2
    }
    println(nums)
}
```
```output
10
20
30
0: 10
1: 20
2: 30
[20, 40, 60]
```

## Tranches

Une tranche est une vue sur les éléments d'un tableau, écrite avec une plage :

```v
fn main() {
    data := [1, 2, 3, 4, 5]
    println(data[1..4])
    println(data[..2])
    println(data[3..])
    println(data[..])
}
```
```output
[2, 3, 4]
[1, 2]
[4, 5]
[1, 2, 3, 4, 5]
```

Le début est inclusif et la fin exclusive, donc `data[1..4]` contient les éléments 1, 2 et 3. `a[n]` laisse tomber les `n` premiers et `..n` s'arrête à `n`.

### Indices négatifs et la porte `#`

L'indexation simple rejette les nombres négatifs (`error: negative index -1`). Un `#` entre le tableau et le crochet active la forme depuis la fin :

```v
fn main() {
    a := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
    println(a#[-1])
    println(a#[-3..])
    println(a#[..-3])
    println(a#[20..30])
}
```
```output
9
[7, 8, 9]
[0, 1, 2, 3, 4, 5, 6]
[]
```

`a#[-1]` est le dernier élément, `a#[-3..]` les trois derniers, et `a#[..-3]` laisse tomber les trois derniers. Sur une tranche, la forme `#` écrête aussi : `a#[20..30]` sur un tableau de 10 éléments est un tableau vide, pas une panique.

### Les tranches partagent la mémoire

Une tranche pointe dans le tampon du parent. Écrire à travers elle écrit dans le parent :

```v
fn main() {
    mut a := [1, 2, 3, 4, 5]
    mut s := unsafe { a[1..4] }
    s[0] = 99
    println(a)
    s << 6
    println(a)
    println(s)
}
```
```output
[1, 99, 3, 4, 5]
[1, 99, 3, 4, 5]
[99, 3, 4, 6]
```

`s[0] = 99` a changé `a[1]`. L'ajout est différent : `s << 6` fait grandir la tranche, ce qui clone d'abord le stockage sous-jacent, donc `a` n'est pas touché. Le bloc `unsafe` n'est là que pour garder l'exemple silencieux - V affiche un avis quand une tranche est prise sur un tableau mutable (ou vers une variable mutable), parce qu'un ajout ultérieur clonera. Utilisez `.clone()` quand vous voulez une copie indépendante dès le départ :

```v
fn main() {
    a := [1, 2, 3]
    b := a.clone()
    println(b)
}
```
```output
[1, 2, 3]
```

## Tableaux à taille fixe

`[N]T` est un tableau dont la longueur fait partie du type. Il ne grandit pas, et c'est une valeur : l'affecter copie le tout.

```v
fn main() {
    mut f := [3]int{init: 1}
    mut g := f
    g[0] = 9
    println(f)
    println(g)
}
```
```output
[1, 1, 1]
[9, 1, 1]
```

`f` est resté `[1, 1, 1]` tandis que `g` est devenu `[9, 1, 1]`. Utilisez un tableau fixe pour un tampon dont la taille fait partie de la spécification - un en-tête de 4 octets, un triplet de couleur - et `[]T` pour tout ce qui grandit.

Deux détails sont faciles à trébucher : un tableau fixe s'initialise avec `{}` ou `{init: value}`, pas avec une liste (`[3]int{1, 2, 3}` est une erreur : `array initializer elements must use square brackets`), et en tronçonner un donne un tableau dynamique normal : `f[1..]` est un `[]int`.

## Méthodes à mémoriser

Les méthodes de tableau couvrent l'essentiel de ce qu'un programme fait d'une liste :

```v
fn main() {
    mut nums := [5, 3, 9, 1]
    nums.sort()
    println(nums)
    nums.sort(a > b)
    println(nums)
    println(nums.index(9))
    println(nums.index(42))
    println(nums.contains(3))
    println(nums.filter(it % 2 == 0))
    println(nums.map(it * 2))
    println(nums.any(it == 3))
    println(nums.all(it > 0))
    println(nums.count(it > 3))
    println(['a', 'b'].join('-'))
}
```
```output
[1, 3, 5, 9]
[9, 5, 3, 1]
0
-1
true
[]
[18, 10, 6, 2]
true
true
2
a-b
```

`it` est l'élément courant dans `filter`, `map`, `any`, `all` et `count`. `sort()` trie en ordre croissant et `sort(a > b)` en décroissant. `index` renvoie `-1` quand la valeur est absente.

L'insertion et la suppression décalent les éléments :

```v
fn main() {
    mut a := [3, 1, 2]
    a.insert(1, 9)
    a.prepend(0)
    println(a)
    println(a.pop())
    a.pop_left()
    a.delete(0)
    println(a)
}
```
```output
[0, 3, 9, 1, 2]
2
[9, 1]
```

`pop` supprime le dernier élément, `pop_left` le premier, `delete(i)` l'élément en `i`. `reverse()` renvoie une copie inversée et `reverse_in_place()` inverse le tableau lui-même.

## Le module arrays

Le module `arrays` de la bibliothèque standard contient les algorithmes qui n'ont pas leur place sur chaque tableau : recherche, repli, découpage en morceaux, opérations ensemblistes.

```v
import arrays

fn main() {
    println(arrays.sum([1, 2, 3])!)
    println(arrays.max([3, 1, 2])!)
    println(arrays.binary_search([1, 3, 5, 7], 5)!)
}
```
```output
6
3
2
```

Les fonctions qui peuvent échouer renvoient un résultat, donc elles se déballent avec `!` ; la liste complète est dans `v doc arrays`.

## Pour aller plus loin

- **Une variable tableau est un en-tête, pas les données.** Elle contient un pointeur, une longueur et une capacité. `mut b := a` copie l'en-tête, donc `b[0] = 99` est visible aussi à travers `a`. `.clone()` copie le tampon.
- **Les vérifications de propriété de V empêchent l'aliasing dangereux.** Copier un tableau d'une variable immuable dans une variable `mut` est rejeté :
  `` `c` aliases mutable data from an immutable value, clone it first (or use `unsafe`) ``.
- **La capacité grandit géométriquement.** L'ajout double la capacité quand le tableau est plein (2, 4, 8, 16...), c'est pourquoi `<<` est bon marché en moyenne :

  ```v
  fn main() {
      mut a := []int{}
      for i in 0 .. 5 {
          a << i
      }
      println(a.len)
      println(a.cap)
  }
  ```
```output
5
8
```

- **Ajouter un tableau ajoute ses éléments.** `a << b` où les deux sont des `[]int` étend `a` avec tout `b`, et `[0, ...a, 5]` étale un tableau dans un littéral :

  ```v
  fn main() {
      mut a := [1, 2]
      b := [3, 4]
      a << b
      println(a)
      println([0, ...a, 5])
  }
  ```
```output
[1, 2, 3, 4]
[0, 1, 2, 3, 4, 5]
```

- **`join` est pour les chaînes.** `['a', 'b'].join('-')` fonctionne parce que le type des éléments est `string` ; `[1, 2].join('-')` donne `unknown function: join`. Convertissez d'abord avec `.map(it.str())`.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Lire `a[a.len]` | `V panic: array.get: index out of range` | N'indexez que `0 .. a.len - 1` |
| `a[-1]` | `error: negative index -1` | Utilisez `a#[-1]` |
| `[1, 2].join('-')` | `unknown function: join` | Convertissez en chaînes d'abord |
| Ajouter à un tableau immuable | `a` is immutable, declare it with `mut` | `mut a := ...` |
| Croire que `b := a` copie | Les deux noms partagent le tampon | Utilisez `a.clone()` |
| Ajouter à une tranche en attendant que le parent grandisse | La tranche clone son tampon | Gardez le parent, ou utilisez le résultat de la tranche |
| `[3]int{1, 2, 3}` | `array initializer elements must use square brackets` | `[3]int{}` puis affectez, ou `{init: 7}` |

## Référence

| Forme | Signification |
|---|---|
| `[]T{}` / `[]T{len: n}` / `[]T{len: n, init: v}` / `[]T{cap: n}` | Crée un tableau dynamique |
| `[N]T{}` / `[N]T{init: v}` | Crée un tableau fixe |
| `a << v` | Ajoute un élément (ou tous les éléments d'un tableau) |
| `a[i]`, `a[i] = v` | Index vérifié |
| `a#[-1]` | Index depuis la fin |
| `a[1..3]`, `a[..3]`, `a[1..]`, `a[..]` | Tranche |
| `a#[..-3]`, `a#[-3..]` | Tranche depuis la fin (écrêtée) |
| `a.len`, `a.cap` | Longueur et capacité |
| `a.clone()` | Copie indépendante |
| `for v in a`, `for i, v in a`, `for mut v in a` | Itération |
| `a.sort()`, `a.sort(a > b)` | Trie croissant / avec un comparateur |
| `a.filter(it > 0)`, `a.map(it * 2)`, `a.any(...)`, `a.all(...)`, `a.count(...)` | Aides fonctionnelles |
| `a.contains(v)`, `a.index(v)` | Recherche (`index` vaut `-1` si absent) |
| `a.insert(i, v)`, `a.delete(i)`, `a.prepend(v)`, `a.pop()`, `a.pop_left()` | Modifier par position |

## Exercices

1. Écrivez une fonction qui renvoie le plus grand élément de `[]int` sans utiliser `sort`.
2. Construisez une matrice `[][]int` et écrivez une fonction qui la transpose.
3. Avec `filter` et `map` uniquement, transformez `[1, 2, 3, 4, 5]` en `[4, 8]`.

## Suivant

[Maps](ch08-02-maps.md)
