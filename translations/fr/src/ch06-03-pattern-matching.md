# Filtrage par motif

`match` est la branche multi-voies de V. Il compare une valeur à une liste de motifs, exécute la première branche qui convient, et - contrairement à un `switch` de beaucoup de langages - c'est une expression, donc la construction entière peut produire une valeur. Il fonctionne sur les nombres, chaînes, runes, enums, options et types somme, ce qui en fait le compagnon naturel du [Chapitre 6](ch06-enums-and-sum-types.md).

## Les bases

Chaque branche est un motif suivi d'un bloc. `else` attrape ce qu'aucun motif n'a apparié :

```v
fn grade(n int) string {
    return match n {
        0, 1, 2 { 'low' }
        3...5 { 'mid' }
        6...100 { 'high' }
        else { 'other' }
    }
}

fn main() {
    for n in [0, 4, 6, 101] {
        println('${n}: ${grade(n)}')
    }
}
```
```output
0: low
4: mid
6: high
101: other
```

Les virgules listent plusieurs valeurs pour une branche, et `a...b` est une plage inclusive : `3...5` apparie `3`, `4` et `5`. La branche `else` attrape les valeurs que les motifs ne couvrent pas - sans elle, un `int` non apparié produit silencieusement la valeur zéro.

La même forme fonctionne sur les chaînes, et l'expression finale de la branche appariée est la valeur du `match` entier :

```v
fn shell(os_name string) string {
    return match os_name {
        'windows' { 'PowerShell' }
        'linux' { 'bash' }
        else { 'unknown' }
    }
}

fn main() {
    println(shell('windows'))
    println(shell('linux'))
    println(shell('plan9'))
}
```
```output
PowerShell
bash
unknown
```

## Faire correspondre des conditions

Apparier `true` transforme `match` en chaîne `if - else if - else` :

```v
fn size(n int) string {
    return match true {
        n > 10 { 'big' }
        n > 3 { 'medium' }
        else { 'small' }
    }
}

fn main() {
    println(size(20))
    println(size(5))
    println(size(1))
}
```
```output
big
medium
small
```

C'est la façon idiomatique d'écrire des branches gardées - une condition par branche, par ordre de priorité.

## Enums

Pour un enum, `.variant` est un raccourci pour `Enum.variant`, et les branches se lisent comme une machine à états :

```v
enum Direction {
    north
    south
    east
    west
}

fn turn(d Direction) string {
    return match d {
        .north { 'turning north' }
        .south { 'turning south' }
        .east { 'turning east' }
        .west { 'turning west' }
    }
}

fn main() {
    println(turn(.north))
    println(turn(.west))
}
```
```output
turning north
turning west
```

## Types somme

Apparier un type somme nomme les types des variantes. Dans une branche, la valeur est rétrécie à ce type :

```v
type Shape = Circle | Rect

struct Circle {
    radius f64
}

struct Rect {
    w f64
    h f64
}

fn area(s Shape) f64 {
    return match s {
        Circle {
            c := s
            3.14 * c.radius * c.radius
        }
        Rect { s.w * s.h }
    }
}

fn main() {
    println(area(Circle{radius: 2.0}))
    println(area(Rect{w: 2.0, h: 3.0}))
}
```
```output
12.56
6.0
```

Il n'y a pas de `else` ici, et le compilateur impose que chaque variante soit couverte : une branche manquante est une erreur, et un `else` inutile aussi.

## Options

Une valeur optionnelle s'apparie sur `none` ; tout le reste va dans `else` :

```v
fn maybe(n int) ?int {
    if n > 0 {
        return n
    }
    return none
}

fn main() {
    o := maybe(3)
    match o {
        none { println('none') }
        else { println('some value') }
    }
    if v := maybe(5) {
        println('unwrapped ${v}')
    } else {
        println('none')
    }
}
```
```output
some value
unwrapped 5
```

Dans la branche `else`, `o` est toujours un `?int` - pour utiliser la valeur, déballez-la avec `if v := o { ... }` ou `or`.

## Pour aller plus loin

### Les plages sont inclusives et utilisent trois points

`1...5` apparie `1` à `5`. La forme exclusive `1..5` est rejetée :

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

Les plages fonctionnent sur `int` et `rune` (et les constantes de ces types) :

```v
fn classify(c rune) string {
    return match c {
        `a`...`z` { 'lower' }
        `A`...`Z` { 'upper' }
        `0`...`9` { 'digit' }
        else { 'other' }
    }
}

fn main() {
    for c in [`q`, `Q`, `5`, `!`] {
        println('${c} ${classify(c)}')
    }
}
```
```output
q lower
Q upper
5 digit
! other
```

### Les matchs sur enum ne sont pas vérifiés, ceux sur type somme oui

Un `match` sur un enum compile même quand une variante manque. Si cette variante se présente à l'exécution, l'expression produit un résultat indéfini - une chaîne vide dans une exécution, un crash dans une autre. Listez toujours chaque variante ou ajoutez `else`.

Un `match` sur un type somme est vérifié à la compilation, donc l'habitude de sécurité des enums y est inutile - et `else` est interdit une fois tout couvert.

### Les tableaux s'apparient par contenu

Un motif peut être un tableau, et il compare élément par élément :

```v
fn main() {
    a := [1, 2]
    b := [1, 2]
    match a {
        b { println('same contents') }
        else { println('different') }
    }
    match [1, 2] {
        [1, 3] { println('wrong') }
        [1, 2] { println('right') }
        else { println('else') }
    }
}
```
```output
same contents
right
```

### Ce qui ne peut pas être un motif

- Les littéraux de struct : `Point{x: 1, y: 2}` est une erreur de syntaxe dans une branche de match. Appariez plutôt un champ, ou utilisez `if`.
- Une valeur dans une option : `match o { 5 { ... } }` est rejeté avec `` match expression with Option type only checks against `none` ``. Déballez d'abord.
- Les branches `ok` / `err` pour les résultats : V n'a pas de tels motifs. Traitez un `!T` avec `or { ... }` ou `!`.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `1..5` dans une branche | `` match only supports inclusive (`...`) ranges `` | Écrivez `1...5` |
| Variante d'enum manquante sans `else` | Compile ; résultat indéfini à l'exécution | Couvrez chaque variante ou ajoutez `else` |
| Variante de type somme manquante | `` match must be exhaustive `` | Ajoutez la branche |
| `else` sur un match de type somme exhaustif | `` match expression is exhaustive, `else` is unnecessary `` | Retirez `else` |
| Apparier une option contre une valeur | `` only checks against `none` `` | Déballez avec `if v := o` |
| `ok` / `err` dans un match | `` undefined ident: `ok` `` | Utilisez `or { ... }` ou `!` |
| `Point{x: 1}` comme motif | `` invalid expression: unexpected token `{` `` | Appariez `p.x`, ou utilisez `if` |

## Référence

| Motif | Apparie |
|---|---|
| `5` | Une valeur exacte |
| `1, 2` | N'importe laquelle de plusieurs valeurs |
| `1...5` | Une plage inclusive |
| `'text'` | Une chaîne |
| `.variant` | Une variante d'enum |
| `Type { ... }` | Une variante de type somme, rétrécie |
| `none` | Une option vide |
| `else` | Tout ce qui n'est pas apparié ci-dessus |
| `match true { cond { ... } }` | Des conditions booléennes |

## Exercices

1. Écrivez `fn season(month int) string` avec des plages, et `else` pour les mois invalides.
2. Appariez un `?string` : affichez `none` pour le cas vide et déballez la valeur sinon.
3. Étendez `Shape` avec une variante `Square` et traitez-la dans `area` et dans un nouveau `match` sans `else`.

## Suivant

[Structs, enums et match](ch06-04-by-example-structs-and-enums.md)
