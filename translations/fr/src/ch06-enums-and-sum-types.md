# Chapitre 6 : Enums et types somme

Deux types pour « l'un d'un ensemble fixe de choses ». Un enum est l'un d'un ensemble fixe de constantes nommées - une couleur, un état, une direction. Un type somme est l'un d'un ensemble fixe de *types* - une forme qui est soit un cercle soit un rectangle, une valeur qui est soit un int soit une string. Les deux sont des types vérifiés, et les deux s'associent naturellement avec `match`, la construction de filtrage par motif de V.

## Enums

Un enum déclare un ensemble de variantes. Chaque variante a une valeur entière, et le compilateur vérifie qu'une valeur du type enum est l'une d'elles :

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.blue
    println(c)
    println(int(c))
    match c {
        .red { println('warm') }
        .green { println('cool') }
        .blue { println('cool') }
    }
}
```
```output
blue
2
cool
```

Dans une branche de `match`, `.red` est un raccourci pour `Color.red`. Les enums peuvent aussi porter des valeurs explicites (`ok = 200`), utiliser une base entière plus étroite (`enum Code as u8`), agir comme des drapeaux binaires avec `@[flag]`, et se convertir depuis et vers `int`. Tout cela est dans [Enums](ch06-01-enums.md).

## Types somme

Un type somme nomme une union de types existants :

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    println(area(Circle{radius: 5.0}))
    println(area(Rectangle{width: 10.0, height: 20.0}))
}
```
```output
78.5
200.0
```

Dans une branche `Circle`, le compilateur sait que `s` est un `Circle`, donc `s.radius` est légal. Ce rétrécissement est le but : le match traite chaque variante, et chaque branche voit le bon type. L'histoire complète, y compris les vérifications `is` et les transtypages `as`, est dans [Types somme](ch06-02-sum-types.md).

## Filtrage par motif

`match` compare une valeur à des branches et exécute la première qui convient. C'est aussi une expression, donc il peut produire une valeur :

```v
fn describe(x ?int) string {
    if v := x {
        return 'value: ${v}'
    }
    return 'no value'
}

fn main() {
    println(describe(42))
    println(describe(none))
}
```
```output
value: 42
no value
```

`if v := x` déballe un optionnel seulement quand il a une valeur - l'une de plusieurs formes de motif couvertes dans [Filtrage par motif](ch06-03-pattern-matching.md).

## Pour aller plus loin : l'exhaustivité n'est pas uniforme

Un match sur un type somme doit couvrir chaque variante, sinon le compilateur le rejette. Un match sur un enum n'est *pas* vérifié de la même façon : omettre une variante compile, et la valeur non appariée tombe dans un résultat indéfini. Listez toujours chaque variante d'enum, ou ajoutez `else`. Cette asymétrie est facile à manquer et vaut la peine d'être retenue ; elle est démontrée dans [Filtrage par motif](ch06-03-pattern-matching.md).

## Dans ce chapitre

| Page | Ce qu'elle couvre |
|---|---|
| [Enums](ch06-01-enums.md) | Variantes, valeurs, `from`, drapeaux, types sous-jacents |
| [Types somme](ch06-02-sum-types.md) | Unions de types, `is`, `as`, méthodes, exhaustivité |
| [Filtrage par motif](ch06-03-pattern-matching.md) | Formes de `match`, plages, options, gardes via `match true` |
| [Structs, enums et match](ch06-04-by-example-structs-and-enums.md) | |

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `match` sur un enum sans `else` et en omettant une variante | Compile ; la valeur non appariée produit un résultat indéfini | Couvrez chaque variante ou ajoutez `else` |
| `match` sur un type somme sans `else` et en omettant une variante | `` match must be exhaustive `` | Ajoutez la branche, ou `else` |
| `s.radius` hors d'une branche `Circle` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Rétrécissez d'abord avec `match` ou `is` |
| `Color(2)` transtypé depuis un int | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | Utilisez `Color.from(2)` |
| `match` sur une option contre une valeur | `` only checks against none `` | Déballez d'abord : `if v := x { ... }` |

## Exercices

1. Modélisez un feu de circulation comme un enum avec une méthode `next()`, et faites un match dessus.
2. Définissez `type Expr = int | string` et écrivez `describe(e Expr) string`.
3. Écrivez un match sur un enum qui omet une variante, puis ajoutez `else` et expliquez la différence.

## Suivant

[Chapitre 7 : Modules et paquets](ch07-modules-and-packages.md)
