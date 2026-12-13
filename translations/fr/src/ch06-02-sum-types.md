# Types somme

Un type somme est un type qui contient exactement l'un d'un ensemble fixe d'autres types. C'est la réponse de V à « cette valeur est soit un cercle soit un rectangle » sans recourir à une interface ou à un blob non typé : le compilateur connaît chaque variante possible, et un `match` peut traiter chacune avec les bons champs.

## Les bases

Déclarez un type somme avec `type Name = A | B | C` :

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
    c := Circle{radius: 5.0}
    r := Rectangle{width: 10.0, height: 20.0}
    println(area(c))
    println(area(r))
}
```
```output
78.5
200.0
```

Passer un `Circle` là où un `Shape` est attendu convertit implicitement. Dans la branche `Circle`, le compilateur rétrécit `s` en `Circle`, donc `s.radius` est légal. La conversion peut aussi être explicite : `Shape(c)`.

## `is` et `as`

`is` teste la variante, et dans un `if` il rétrécit le type :

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn describe(s Shape) string {
    if s is Circle {
        return 'circle with radius ${s.radius}'
    }
    return 'rectangle'
}

fn main() {
    println(describe(Circle{radius: 2.0}))
    println(describe(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
circle with radius 2.0
rectangle
```

`as` convertit une valeur somme en variante quand vous savez déjà laquelle c'est :

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    s := Shape(Circle{radius: 2.0})
    if s is Circle {
        c := s as Circle
        println(c.radius)
    }
}
```
```output
2.0
```

Un transtypage `as` sur la mauvaise variante est une panique à l'exécution, pas une erreur de compilation. La panique affiche `as cast: cannot cast main.Rectangle to main.Circle`. Préférez `match` ou une vérification `is`.

## Plusieurs variantes dans une branche

Une branche peut lister plus d'un type quand ils sont traités de la même façon :

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn kind(s Shape) string {
    return match s {
        Circle, Rectangle { 'shape' }
    }
}

fn main() {
    println(kind(Circle{radius: 1.0}))
    println(kind(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
shape
shape
```

La branche ne rétrécit pas vers une seule variante, donc vous ne pouvez pas y lire de champs propres à une variante.

## Méthodes sur un type somme

Les méthodes s'attachent au type somme comme à n'importe quel type, et chacune fait un match sur `self` :

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn (s Shape) area() f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn (s Shape) str() string {
    return match s {
        Circle { 'circle(${s.radius})' }
        Rectangle { 'rect(${s.width}x${s.height})' }
    }
}

fn main() {
    shapes := [Shape(Circle{radius: 1.0}), Shape(Rectangle{width: 2.0, height: 3.0})]
    for s in shapes {
        println('${s} area=${s.area()}')
    }
}
```
```output
circle(1.0) area=3.14
rect(2.0x3.0) area=6.0
```

## Primitifs et tableaux comme variantes

Les variantes n'ont pas à être des structs - tout type fonctionne, y compris les primitifs, les tableaux et les références :

```v
type Value = int | string | []int

fn show(v Value) string {
    return match v {
        int { 'int ${v}' }
        string { 'string ${v}' }
        []int { 'ints ${v}' }
    }
}

fn main() {
    println(show(1))
    println(show('hi'))
    println(show([1, 2]))
}
```
```output
int 1
string hi
ints [1, 2]
```

## Pour aller plus loin

### Les matchs doivent être exhaustifs

Chaque variante du type somme doit apparaître dans un `match`, sinon le compilateur le rejette :

```v ignore
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { s.radius } // error: match must be exhaustive (add `Rectangle` or `else`)
    }
}
```

Une fois chaque variante couverte, ajouter `else` devient lui-même une erreur : le compilateur dit que le match est exhaustif et que `else` est inutile. N'utilisez `else` que tant qu'une variante n'est réellement pas traitée.

### Égalité et affichage

Les valeurs somme se comparent avec `==` et `!=` quand leurs charges le font, et s'affichent comme le type somme enveloppant la variante :

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    a := Shape(Circle{radius: 1.0})
    b := Shape(Circle{radius: 1.0})
    c := Shape(Rectangle{width: 1.0, height: 2.0})
    println(a == b)
    println(a == c)
    println(a)
}
```
```output
true
false
Shape(Circle{
    radius: 1.0
})
```

### Une déclaration `type` à un seul type est un type distinct

`type One = Circle` n'est pas un alias : c'est un nouveau type nommé dont la seule variante est `Circle`, et il s'affiche `One(Circle{...})`.

### Les types somme peuvent contenir des références

Une variante peut être une référence, ce qui évite à une structure récursive de copier ses enfants :

```v
type Node = &Leaf | &Branch

struct Leaf {
    value int
}

struct Branch {
    left  int
    right int
}

fn main() {
    l := &Leaf{value: 1}
    n := Node(l)
    println(n is &Leaf)
    println(match n {
        &Leaf { n.value }
        &Branch { n.left + n.right }
    })
}
```
```output
true
1
```

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Omettre une variante dans `match` | `` match must be exhaustive `` | Ajoutez la branche ou `else` |
| `else` alors que toutes les variantes sont couvertes | `` match expression is exhaustive, `else` is unnecessary `` | Retirez le `else` |
| `s.radius` sans rétrécissement | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Utilisez une branche `Circle` ou `if s is Circle` |
| `s as Circle` sur un `Rectangle` | Panique à l'exécution : `as cast: cannot cast ...` | Vérifiez avec `is` d'abord, ou utilisez `match` |
| Ajouter `none` comme variante | `` named sum type cannot have none as its variant `` | Utilisez `?Shape` pour un type somme optionnel |
| Attendre le dispatch dynamique d'une interface | Un type somme est un ensemble fermé de types concrets | Utilisez une interface pour du polymorphisme ouvert |

## Référence

| Forme | Signification |
|---|---|
| `type S = A ...` | Déclarez un type somme ; les variantes sont séparées par `|` |
| `S(a)` | Convertit une variante en type somme |
| `match s { A { ... } B { ... } }` | Traite chaque variante, rétrécie |
| `s is A` | Teste la variante ; rétrécit dans un `if` |
| `s as A` | Convertit en variante ; panique si c'est la mauvaise |

## Exercices

1. Définissez `type Expr = int | string`, puis écrivez `describe(e Expr) string` avec un `match`.
2. Ajoutez une variante `Square` à `Shape` et une méthode `perimeter()` qui traite chaque variante.
3. Appelez `as` sur la mauvaise variante une fois, lisez la panique, puis réécrivez avec `is`.

## Suivant

[Filtrage par motif](ch06-03-pattern-matching.md)
