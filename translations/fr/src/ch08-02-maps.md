# Maps

Une map est une collection de paires clé/valeur : chaque clé apparaît une fois, et retrouver une clé est rapide quel que soit le nombre d'entrées qu'elle contient. Le type est `map[K]V`, où `K` est le type des clés et `V` celui des valeurs.

Les maps sont le bon outil quand vous comptez des choses, les regroupez, ou mémorisez quelque chose sous un nom. Leur ordre d'itération est un détail sur lequel il ne faut pas construire, et ce seul fait cause plus de bugs que tout le reste les concernant réuni.

## Les bases

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Grace'] = 45
    println(ages['Ada'])
    println(ages.len)
    println(ages['Nobody'])
}
```
```output
36
2
0
```

La première ligne crée une map vide. L'affectation insère ou remplace, `.len` compte les entrées, et lire une clé jamais définie renvoie la valeur zéro de `V` - ici `0`. Ce dernier comportement est délibéré : il permet d'écrire un compteur `m[k]++` sans vérification préalable.

Un littéral remplit une map en une seule expression :

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    println(prices['book'])
    println(prices.len)
}
```
```output
12
2
```

### La clé existait-elle ?

La valeur zéro rend une clé absente indiscernable d'un zéro stocké. Quand cela compte, testez l'appartenance avec `in`, ou lisez avec `or` :

```v
fn main() {
    ages := {
        'Ada': 36
    }
    println('Ada' in ages)
    println('Alan' in ages)
    println(ages['Alan'] or { -1 })
    println(ages['Ada']!)
}
```
```output
true
false
-1
36
```

`ages['Alan']!` paniquerait - `V panic: map key does not exist` - parce que `!` affirme que la clé est présente. Utilisez `or` quand l'absence est normale, et `!` seulement quand l'absence est un bug dont vous voulez entendre parler.

### Écrire

L'écriture exige `mut`. Affecter à une clé existante remplace sa valeur :

```v
fn main() {
    mut capitals := map[string]string{}
    capitals['france'] = 'paris'
    capitals['france'] = 'PARIS'
    println(capitals['france'])

    mut counts := map[string]int{}
    counts['a']++
    counts['a']++
    println(counts['a'])
}
```
```output
PARIS
2
```

### Itérer

Une itération de map rend une clé et une valeur. Vous devez déclarer les deux - utilisez `_` pour celle dont vous n'avez pas besoin :

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut total := 0
    for _, price in prices {
        total += price
    }
    println(total)
}
```
```output
14
```

`for v in m` est une erreur de compilation : `declare a key and a value variable when ranging a map`.

**Ne vous fiez pas à l'ordre d'itération.** La doc de V décrit actuellement l'ordre d'insertion, mais cette garantie est explicitement autorisée à changer, donc ne construisez jamais de logique sur la clé qui vient en premier. Quand la sortie doit être stable, collectez les clés et triez-les :

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut keys := prices.keys()
    keys.sort()
    for key in keys {
        println('${key}: ${prices[key]}')
    }
}
```
```output
book: 12
pencil: 2
```

### Supprimer et vider

```v
fn main() {
    mut cache := map[string]int{}
    for i in 0 .. 4 {
        cache['k${i}'] = i
    }
    assert cache.len == 4
    cache.delete('k1')
    assert cache.len == 3
    assert 'k1' !in cache
    cache.clear()
    assert cache.len == 0
}
```

## Valeurs de tout type

Une valeur de map peut elle-même être une collection, ce qui est la façon habituelle d'écrire le regroupement et le comptage :

```v
fn main() {
    mut words := map[string][]int{}
    words['a'] << 1
    words['a'] << 2
    println(words['a'])
    println(words.len)
}
```
```output
[1, 2]
1
```

`words['a']` sur une clé absente se lit comme un tableau vide, et `<<` le remplit ensuite - l'entrée est créée par l'écriture. Les maps imbriquées se comportent pareil à l'écriture :

```v
fn main() {
    mut m := map[string]map[string]int{}
    m['a']['b'] = 1
    println(m['a']['b'])
    println(m.len)
}
```
```output
1
1
```

La lecture d'une clé imbriquée absente renvoie toujours la valeur zéro, donc `m['missing']['x']` vaut `0` ; seule une écriture crée la map interne.

## Les maps sont des références

Une variable map pointe vers des données partagées, et V 0.5.3 ne vous laisse pas copier cette référence par affectation :

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

Utilisez `.clone()` pour une copie indépendante, ou passez la map à une fonction :

```v
fn add(mut m map[string]int) {
    m['x'] = 1
}

fn main() {
    mut m := map[string]int{}
    add(mut m)
    println(m.len)
    mut c := m.clone()
    c['y'] = 2
    println(m.len)
    println(c.len)
}
```
```output
1
1
2
```

Une map stockée dans une struct est partagée avec quiconque lit le champ :

```v
struct Registry {
mut:
    counts map[string]int
}

fn (mut r Registry) add(word string) {
    r.counts[word]++
}

fn main() {
    mut r := Registry{}
    r.add('the')
    r.add('the')
    r.add('cat')
    println(r.counts['the'])
    println(r.counts.len)
}
```
```output
2
2
```

## Clés

Les types de clés pris en charge incluent les chaînes, entiers, booléens, runes, enums et flottants :

```v
enum Color {
    red
    green
}

fn main() {
    mut by_color := map[Color]int{}
    by_color[.red] = 1
    println(by_color[.red])

    mut by_rune := map[rune]int{}
    by_rune[`a`] = 2
    println(by_rune[`a`])

    mut by_bool := map[bool]string{}
    by_bool[true] = 'yes'
    println(by_bool[true])

    mut by_float := map[f64]int{}
    by_float[1.5] = 3
    println(by_float[1.5])
}
```
```output
1
2
yes
3
```

Une struct n'est pas un type de clé pris en charge : `map key type 'Key' not supported`. Les tableaux sont acceptés comme clés en 0.5.3, mais ils sont hachés par identité plutôt que par contenu - stocker sous `[1, 2]` et rechercher un nouveau littéral `[1, 2]` ne trouve pas l'entrée. Utilisez plutôt une clé chaîne, entière ou enum.

## Pour aller plus loin

- **L'ordre est un détail sur lequel ne pas compter.** Aujourd'hui il suit l'insertion, mais la doc permet que cela change ; traitez tout ordre comme un accident.
- **`keys()` et `values()` suivent l'ordre d'itération de la map**, sur lequel vous ne devez pas compter ; triez-les avant de les utiliser pour une sortie.
- **L'égalité compare le contenu.** `m == n` est vrai quand les deux maps ont les mêmes clés et valeurs, y compris les valeurs imbriquées :

  ```v
  fn main() {
      a := {
          'x': 1
      }
      b := {
          'x': 1
      }
      c := {
          'x': 2
      }
      println(a == b)
      println(a == c)
  }
  ```
```output
true
false
```

- **Supprimer ou insérer pendant une itération** est facile à rater. Collectez d'abord les clés, puis supprimez ou mettez à jour.
- **`for k, mut v in m` modifie les valeurs sur place**, ce qui est pratique pour normaliser une map :

  ```v
  fn main() {
      mut m := {
          'a': 1
      }
      for _, mut v in m {
          v += 10
      }
      println(m['a'])
  }
  ```
```output
11
```

- **Une recherche dans une map est une recherche par hachage.** Le coût moyen ne grandit pas avec le nombre d'entrées, c'est pourquoi les maps battent le parcours d'un tableau pour tester l'appartenance.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m` ou `for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()`, ou passez-la à une fonction |
| Dépendre de l'ordre d'itération d'une map | La doc permet que l'ordre change | Triez d'abord les clés |
| Traiter une clé absente comme une erreur | Vous obtenez la valeur zéro, ou une panique avec `!` | Utilisez `in` ou `or` |
| `m['missing']!` | `V panic: map key does not exist` | Utilisez `or { ... }` |
| Une struct comme clé | `map key type 'Key' not supported` | Utilisez une chaîne ou un enum |
| Un tableau comme clé en attendant l'égalité de contenu | La recherche se fait par identité ; un nouveau littéral rate | Utilisez une clé chaîne |
| Écrire dans une map sans `mut` | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## Référence

| Forme | Signification |
|---|---|
| `map[K]V{}` | Map vide |
| `{'a': 1, 'b': 2}` | Littéral (type inféré) |
| `m[k]` | Lecture, valeur zéro si absente |
| `m[k] = v` | Insère ou remplace (exige `mut`) |
| `m[k]++` | Incrémente, en partant de zéro |
| `k in m`, `k !in m` | Appartenance |
| `m[k] or { default }` | Lecture avec repli |
| `m[k]!` | Lecture, panique si absente |
| `m.len` | Nombre d'entrées |
| `m.delete(k)`, `m.clear()` | Supprime une / toutes |
| `m.keys()`, `m.values()` | Clés / valeurs (ne comptez pas sur l'ordre) |
| `m.clone()` | Copie indépendante |
| `m == n` | Égalité de contenu |
| `for k, v in m`, `for k, mut v in m` | Itération (ne comptez pas sur l'ordre) |

## Exercices

1. Écrivez `fn invert(m map[string]int) map[int]string`.
2. Écrivez une fonction qui donne le mot le plus fréquent d'une tranche de chaînes.
3. Prédisez ce que fait `map[[]int]bool` quand vous stockez sous un tableau et recherchez un littéral égal, puis vérifiez et expliquez le résultat.

## Suivant

[Chaînes de caractères](ch08-03-strings.md)
