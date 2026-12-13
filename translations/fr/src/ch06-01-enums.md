# Enums

Un enum est un type avec un ensemble fixe de valeurs nommées. Il transforme un ensemble de constantes en un type que le compilateur peut vérifier, donc une fonction qui prend un `Color` ne peut pas recevoir un jour de la semaine. Chaque variante a une valeur entière sous le capot, ce qui rend les enums peu coûteux, hachables et faciles à convertir.

## Déclarer un enum

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

Dans une branche de `match`, `.up` signifie `Direction.up` - le type est déjà connu par la valeur appariée. Le raccourci fonctionne aussi dans les affectations quand le type cible est connu (`steps = .left`).

## Valeurs et conversion

Par défaut la première variante vaut `0` et chacune des suivantes un de plus, donc un enum se convertit en `int` :

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

Après une valeur explicite, la numérotation continue à partir d'elle :

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b` vaut `0` (un après `-1`) et `d` vaut `11` (un après `10`).

`E.from(n)` va dans l'autre sens et renvoie un résultat, car tout entier n'est pas une variante :

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

`from` échoue avec `invalid value` pour un nombre hors plage.

## `str()` et noms personnalisés

`str()` renvoie l'identifiant de la variante sous forme de chaîne, et `println` l'utilise :

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

Définir votre propre méthode `str()` remplace ce défaut :

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## Types entiers sous-jacents

Par défaut le type sous-jacent est `int`. `as` en choisit un plus étroit, ce qui réduit la taille de la valeur :

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## Enums de drapeaux

`@[flag]` transforme les variantes en drapeaux binaires - valeurs `1`, `2`, `4`, ... - donc ils se combinent avec `|` et se testent avec `&` ou `.has()` :

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

Les drapeaux sont idéaux pour les ensembles d'options qui voyagent comme un seul entier.

## Enums comme clés de map

Les enums sont hachables, donc ils conviennent bien comme clés de map - une table d'états, ou un libellé par option :

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## Pour aller plus loin

### Les valeurs doivent être uniques

Deux variantes avec la même valeur sont une erreur de compilation :

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

Le compilateur suggère `@[_allow_multiple_values]` quand les doublons sont délibérés - par exemple des alias d'un même état - mais usez-en avec parcimonie, car `str()` et `from()` ne peuvent nommer qu'un seul des doublons.

### Seule l'égalité est définie

`==` et `!=` fonctionnent sur les enums ; l'ordre non :

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

Convertissez avec `int()` quand vous devez comparer ou faire de l'arithmétique.

### Transtyper un entier en enum est risqué

`E.from(n)` est vérifié ; un transtypage brut ne l'est pas, et V exige que vous le disiez :

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### Les matchs sur enum ne sont pas vérifiés pour l'exhaustivité

Contrairement à un match sur un type somme, un match sur un enum n'a pas besoin de couvrir chaque variante. Si la valeur n'atteint aucune branche, le résultat est indéfini - souvent la valeur zéro, parfois pire. Couvrez toujours chaque variante, ou ajoutez `else`.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Deux variantes avec la même valeur | `` enum value `1` already exists `` | Donnez à chacune une valeur unique, ou optez pour `@[_allow_multiple_values]` |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | Comparez `int(a) < int(b)` |
| `Color(2)` sans `unsafe` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | Utilisez `Color.from(2)` |
| Un `match` non exhaustif sur un enum | Compile ; les valeurs non appariées produisent un résultat indéfini | Listez chaque variante ou ajoutez `else` |
| Croire que `str()` renvoie un libellé personnalisé | Il renvoie l'identifiant sauf si vous l'écrasez | Définissez `fn (e E) str() string` |

## Référence

| Forme | Signification |
|---|---|
| `enum E { a b c }` | Variantes de valeurs `0`, `1`, `2` |
| `enum E { a = 10 b }` | Valeurs explicites et continuées |
| `enum E as u8` | Type entier sous-jacent plus étroit |
| `@[flag] enum E` | Drapeaux binaires : `1`, `2`, `4`, ... |
| `E.a` / `.a` | Variante qualifiée / raccourcie |
| `int(e)` | L'entier sous-jacent |
| `e.str()` | Le nom de la variante, ou votre version |
| `E.from(n)` | `!E` à partir d'un entier |
| `unsafe { E(n) }` | Transtypage non vérifié depuis un entier |

## Exercices

1. Modélisez un feu de circulation comme un enum avec une méthode `next()` qui cycle rouge, vert, jaune.
2. Écrivez un enum pour les jours de la semaine avec une méthode `is_weekend() bool`.
3. Donnez à un enum `@[flag]` de permissions les valeurs `read`, `write`, `exec` ; combinez-en deux et testez chacune avec `has()`.

## Suivant

[Types somme](ch06-02-sum-types.md)
