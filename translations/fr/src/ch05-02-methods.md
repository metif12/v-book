# Méthodes

Une méthode est une fonction avec un récepteur : la valeur sur laquelle elle est appelée. Le récepteur s'écrit entre parenthèses avant le nom :

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.str())
    println(p)
    println('p = ${p}')
}
```
```output
(10, 20)
(10, 20)
p = (10, 20)
```

`str()` est spéciale : `println` et l'interpolation de chaînes l'appellent quand un type la définit, c'est pourquoi la struct s'affiche `(10, 20)` au lieu de ses champs bruts.

## Les récepteurs valeur travaillent sur une copie

Un récepteur sans `mut` est une copie de la valeur. La méthode peut la lire, et la modifier ne modifierait que la copie :

```v
struct Counter {
mut:
    n int
}

fn (c Counter) peek() int {
    return c.n
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{n: 1}
    c.inc()
    println(c.peek())
    println(c.n)
}
```
```output
2
2
```

`inc` a un récepteur `mut` : elle modifie l'original, et la variable doit être déclarée `mut` au site d'appel. `peek` ne peut rien modifier.

## Récepteurs pointeur

`&T` comme récepteur passe l'adresse au lieu de la valeur - utile pour les grosses structs que vous voulez seulement lire :

```v
struct Point {
    x int
    y int
}

fn (p &Point) shifted(dx int) Point {
    return Point{x: p.x + dx, y: p.y}
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.shifted(5))
}
```
```output
Point{
    x: 15
    y: 20
}
```

## Méthodes sur les alias

Un alias de type peut aussi avoir des méthodes, c'est ainsi qu'on ajoute un comportement à un primitif :

```v
type Celsius = f64

fn (c Celsius) fahrenheit() f64 {
    return f64(c) * 9.0 / 5.0 + 32.0
}

fn main() {
    println(Celsius(100).fahrenheit())
}
```
```output
212.0
```

Le transtypage `f64(c)` est nécessaire : un alias est un type distinct, et V convertit explicitement.

## Chaînage

Une méthode qui renvoie une valeur peut être chaînée :

```v
struct Vec {
    x int
    y int
}

fn (v Vec) add(o Vec) Vec {
    return Vec{x: v.x + o.x, y: v.y + o.y}
}

fn main() {
    a := Vec{x: 1, y: 2}
    b := Vec{x: 3, y: 4}
    println(a.add(b).add(a))
}
```
```output
Vec{
    x: 5
    y: 8
}
```

## Pour aller plus loin

- Les méthodes vivent dans l'espace de noms du type : `Point.str` et `Vec.str` n'entrent pas en conflit, mais vous ne pouvez pas surcharger un nom sur le même type avec des types de paramètres différents.
- Un récepteur `mut` est passé par référence - la même règle que les arguments de fonction `mut` ([Fonctions](ch03-03-functions.md)).
- Les ensembles de méthodes d'une interface sont faits de méthodes, donc un type « implémente » une interface en ayant les bonnes méthodes (voir [Fonctionnalités avancées](ch12-advanced-features.md)).

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Appeler une méthode `mut` sur une valeur non `mut` | Erreur de compilation | Déclarez la variable `mut` |
| Croire qu'un récepteur valeur modifie | Il modifie une copie | Utilisez un récepteur `mut` |
| `fn str() string` sans récepteur | C'est une fonction simple, pas une méthode | Ajoutez `(p Point)` |
| Oublier le type du récepteur | Erreur de compilation | Écrivez le récepteur explicitement |

## Exercices

1. Donnez à une struct `Rectangle` des méthodes `area()` et `scale(factor int)`.
2. Définissez `str()` sur une struct `Money` pour qu'elle s'affiche `12.50 USD`.
3. Ajoutez un alias `Celsius` et les deux méthodes `fahrenheit()` et `kelvin()`.

## Suivant

[Structs imbriquées](ch05-03-embedded-structs.md)
