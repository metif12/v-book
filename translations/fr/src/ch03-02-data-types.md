# Types de données

V est à typage statique : chaque valeur a un type que le compilateur connaît avant l'exécution du programme. Les types décident de ce qui tient dans une variable, de ce que signifie une opération, et quelles erreurs sont attrapées à la compilation plutôt qu'en production.

## Types primitifs

| Type | Taille (octets) | Plage ou signification |
|---|---|---|
| `i8` | 1 | -128 à 127 |
| `i16` | 2 | -32 768 à 32 767 |
| `i32` | 4 | -2^31 à 2^31-1 |
| `i64` | 8 | -2^63 à 2^63-1 |
| `int` | mot de la plateforme | 8 octets en 64 bits, 4 en 32 bits |
| `u8` | 1 | 0 à 255 |
| `u16` | 2 | 0 à 65 535 |
| `u32` | 4 | 0 à 2^32-1 |
| `u64` | 8 | 0 à 2^64-1 |
| `f32` | 4 | virgule flottante 32 bits |
| `f64` | 8 | virgule flottante 64 bits |
| `bool` | 1 | `true` ou `false` |
| `rune` | 4 | un point de code Unicode (`u32`) |
| `string` | en-tête | texte UTF-8 |

`i128` et `u128` existent aussi pour les entiers de 128 bits.

L'ancien code V utilise `byte` ; il a été supprimé. Écrivez `u8`.

`isize` et `usize` sont les anciens noms de `int` et `uint` ; le V actuel les déprécie. Rappelez-vous que `int` correspond à la largeur du pointeur de la cible - utilisez `i64`/`i32` (ou `u64`/`u32`) quand la taille ne doit pas dépendre de la cible.

## Entiers

```v
fn main() {
    small := i8(127)
    big := i64(9000000000)
    unsigned := u8(255)
    println('${small} ${big} ${unsigned}')
}
```
```output
127 9000000000 255
```

Un littéral seul est un `int`. Convertissez avec `T(value)` quand vous avez besoin d'une autre largeur :

```v
fn main() {
    n := 42
    wide := i64(n)
    narrow := u8(255)
    println('${n} ${wide} ${narrow}')
}
```
```output
42 42 255
```

## Arithmétique entière

`/` entre entiers jette le reste ; `%` le rend :

```v
fn main() {
    println(7 / 2)
    println(7 % 2)
}
```
```output
3
1
```

Le dépassement reboucle silencieusement - il n'y a pas de panique :

```v
fn main() {
    x := i64(9223372036854775807)
    println(x + 1)
}
```
```output
-9223372036854775808
```

C'est le minimum d'un `i64`. Vérifiez vos plages avant de faire de l'arithmétique sur des valeurs qui peuvent grandir.

## Flottants

`f64` est le type flottant par défaut ; `f32` divise la mémoire par deux au prix de la précision.

```v
fn main() {
    pi := 3.14159
    radius := 2.0
    println(pi * radius * radius)
    println(f64(1) / 3)
}
```
```output
12.56636
0.3333333333333333
```

La virgule flottante est une approximation - ne comparez jamais deux flottants avec `==`.

## Booléens

```v
fn main() {
    ready := true
    println(!ready)
    println(ready && false)
    println(ready || false)
}
```
```output
false
false
true
```

`&&` et `||` court-circuitent : le côté droit n'est pas évalué quand le gauche décide déjà du résultat.

## Chaînes

Un `string` est une séquence d'octets UTF-8. Il est immuable, et il connaît sa propre longueur :

```v
fn main() {
    s := 'héllo'
    println(s.len)      // bytes, not characters
    println(s[0])       // 104: indexing gives a byte (u8)
    println(s.runes())  // the code points
}
```
```output
6
104
[`h`, `é`, `l`, `l`, `o`]
```

`é` est un caractère mais deux octets, c'est pourquoi `len` vaut 6 et `runes()` a 5 entrées. Utilisez `.runes()` quand les caractères comptent.

Construisez des chaînes avec `+`, et ajoutez avec `+=` quand la variable est `mut` :

```v
fn main() {
    name := 'V'
    mut s := 'hello, ' + name
    s += '!'
    println(s)
    println('1 + 1 = ${1 + 1}')
}
```
```output
hello, V!
1 + 1 = 2
```

L'interpolation `${...}` fonctionne dans les chaînes entre guillemets simples et exécute n'importe quelle expression.

## Runes

Une `rune` est un point de code Unicode, écrit entre accents graves :

```v
fn main() {
    r := `A`
    println(r)
    println(int(r))
}
```
```output
A
65
```

## La conversion est toujours explicite

V ne convertit jamais les types dans votre dos :

```v ignore
fn main() {
    a := 1
    b := 2.0
    println(a + b) // does not compile: int and f64 do not mix
}
```

Écrivez la conversion que vous voulez :

```v
fn main() {
    println(int(3.9))   // 3: truncates
    println(f64(7) / 2) // 3.5
    println(u8(200))
}
```
```output
3
3.5
200
```

## Types composites

Les types primitifs sont les feuilles ; les chapitres à venir ajoutent les conteneurs : [tableaux, maps et chaînes](ch08-collections.md), [structs](ch05-structs.md), [enums et types somme](ch06-enums-and-sum-types.md).

```v
fn main() {
    numbers := [1, 2, 3]
    println(numbers)
}
```
```output
[1, 2, 3]
```

## Pour aller plus loin : les tailles

`sizeof(T)` est une constante de compilation. C'est utile quand la taille d'un type compte pour la mémoire ou pour dialoguer avec C :

```v
fn main() {
    println(sizeof(int))
    println(sizeof(i64))
    println(sizeof(bool))
    println(sizeof(rune))
}
```
```output
8
8
1
4
```

`int` suit le mot de la plateforme, donc il vaut 8 ici et 4 sur une compilation 32 bits - ne supposez jamais 4. `bool` fait un octet, et `rune` en fait 4 parce que c'est un `u32`.

## Erreurs courantes

| Erreur | Pourquoi | Correction |
|---|---|---|
| Supposer que `int` fait 32 bits | C'est le mot de la plateforme | Utilisez `i32` quand il faut exactement 4 octets |
| Compter `'é'.len` comme 1 | `len` compte les octets | Utilisez `.runes()` pour les caractères |
| `1 + 2.0` | Pas de conversion implicite | `f64(1) + 2.0` |
| Comparer des flottants avec `==` | Les valeurs sont des approximations | Comparez avec une tolérance |

## Exercices

1. Affichez la taille de chaque type entier avec `sizeof`.
2. Convertissez `2.99` en `int` et expliquez le résultat.
3. Affichez la longueur en octets et le nombre de runes de `'naïve'`.

## Suivant

[Fonctions](ch03-03-functions.md)
