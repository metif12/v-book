# Chapitre 8 : Collections

La plupart des programmes sont surtout des collections : une liste de lignes, une table de correspondance, un morceau de texte. V en a trois que vous utiliserez tous les jours - tableaux, maps et chaînes - plus les modules de la bibliothèque standard qui les étendent. Ce chapitre est la visite ; les trois pages suivantes sont la référence.

## Les bases

### Tableaux

```v
fn main() {
    mut nums := [1, 2, 3]
    nums << 4
    println(nums)
    println(nums.len)
    println(nums#[-1])
}
```
```output
[1, 2, 3, 4]
4
4
```

Les tableaux sont ordonnés et indexables. `<<` ajoute, `.len` compte, et `#[-1]` lit depuis la fin. Voir [Tableaux](ch08-01-arrays.md).

### Maps

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Ada']++
    println(ages['Ada'])
    println(ages.len)
    println('Ada' in ages)
}
```
```output
37
1
true
```

Les maps sont des tables de correspondance indexées par clé. Une clé absente se lit comme la valeur zéro du type des valeurs, `in` teste l'appartenance, et l'ordre d'itération n'est pas quelque chose sur quoi s'appuyer. Voir [Maps](ch08-02-maps.md).

### Chaînes de caractères

```v
fn main() {
    s := 'Hello, World!'
    println(s.len)
    println(s.contains('World'))
    println(s.to_upper())
    println(s.split(', '))
}
```
```output
13
true
HELLO, WORLD!
['Hello', 'World!']
```

Les chaînes sont du texte UTF-8 immuable. `.len` compte les octets, l'indexation rend des octets, et les méthodes renvoient de nouvelles chaînes au lieu de modifier l'originale. Voir [Chaînes de caractères](ch08-03-strings.md).

## Les trois pages

| Page | Type | À utiliser pour |
|---|---|---|
| [Tableaux](ch08-01-arrays.md) | `[]T`, `[N]T` | Séquences ordonnées, piles, tampons |
| [Maps](ch08-02-maps.md) | `map[K]V` | Recherche par clé, comptage, regroupement |
| [Chaînes de caractères](ch08-03-strings.md) | `string` | Texte, analyse, construction de sortie |
| [Collections](ch08-04-by-example-collections.md) | |

## Pour aller plus loin

- **Les trois utilisent `.len`.** C'est un champ de la valeur, pas un appel de méthode.
- **Les tableaux et les maps sont apparentés à des références ; les chaînes sont immuables.** Une variable tableau ou map pointe vers des données partagées, donc les copies demandent de l'attention (`.clone()` quand vous voulez l'indépendance). Une chaîne peut être partagée librement parce que personne ne peut la modifier sur place.
- **L'indexation échoue différemment.** Un indice de tableau hors limites panique ; une clé de map absente renvoie la valeur zéro (ou panique avec `!`) ; un indice de chaîne est un octet.
- **`or` est l'idiome pour « peut-être absent ».** `m[k] or { default }` pour les maps, `s.index(x) or { -1 }` pour les méthodes de chaîne renvoyant une option.
- **V récent : `byte` a disparu.** Utilisez `u8` - c'est ce que rend l'indexation de chaîne.
- **V récent : l'indexation négative s'écrit `a#[-1]`.** `a[-1]` simple est une erreur de compilation.
- **Ne dépendez jamais de l'ordre d'une map.** Triez les clés quand la sortie doit être stable.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `a[-1]` | `negative index -1` | `a#[-1]` |
| Croire que `b := a` copie un tableau | Les deux noms partagent le tampon | `a.clone()` |
| `for v in m` sur une map | Erreur de compilation | `for k, v in m` |
| Afficher une map en attendant un ordre | Ordre non spécifié | Triez les clés |
| Traiter `s[0]` comme un caractère | C'est un octet `u8` | `s.runes()[0]` pour une rune |
| Traiter `s.len` comme des caractères | Des octets, pas des runes | `s.runes().len` |
| `byte(...)` | `unknown function: byte` | `u8(...)` |

## Référence

| Opération | Tableau | Map | Chaîne |
|---|---|---|---|
| Longueur | `a.len` | `m.len` | `s.len` (octets) |
| Lecture | `a[i]` | `m[k]` (zéro si absent) | `s[i]` (`u8`) |
| Écriture | `a[i] = v` | `m[k] = v` | Non autorisée |
| Ajout | `a << v` | - | `s += t` |
| Appartenance | `a.contains(v)` | `k in m` | `s.contains(t)` |
| Itération | `for v in a` | `for k, v in m` | `for r in s.runes()` |
| Copie | `a.clone()` | `m.clone()` | Le partage est sûr |

## Exercices

1. Comptez combien de fois chaque mot apparaît dans une phrase, avec une map.
2. Inversez un tableau sur place sans utiliser `reverse_in_place`.
3. Prenez une chaîne, découpez-la en mots, et reconstruisez-la avec chaque mot capitalisé.

## Suivant

[Chapitre 9 : Gestion des erreurs](ch09-error-handling.md)
