# Chapitre 5 : Structs

Une struct est un groupe nommé de champs : un nouveau type construit à partir de types existants. C'est ainsi que V modélise un point, un utilisateur, une configuration ou un nœud d'arbre, et c'est la forme que prend la majeure partie des données d'un programme. V n'a pas de classes - les structs portent les données, et les méthodes sont des fonctions attachées à un type - donc ce chapitre couvre toute l'histoire de l'objet : définir des structs, leur donner des méthodes, les composer par imbrication, et contrôler ce que les autres modules peuvent voir.

## Les bases

Une déclaration de struct liste les champs sous la forme `name type`, et un littéral de struct les remplit par nom :

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 10, y: 20}
    println('(${p.x}, ${p.y})')
    println(p)
}
```
```output
(10, 20)
Point{
    x: 10
    y: 20
}
```

Les champs se lisent avec un point. Il existe aussi une forme positionnelle, `Point{10, 20}`, qui suit l'ordre de déclaration - utile pour les types courts, risquée dès que l'ordre change.

Les champs de struct sont immuables par défaut, et la variable qui contient la struct aussi. Modifier un champ exige `mut` aux deux endroits :

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

`mut:` est un en-tête de section : chaque champ en dessous est mutable sur une instance `mut`. `pub:`, `pub mut:` et les formes en ligne comme `pub mut d int` contrôlent la visibilité et sont couvertes dans [Modificateurs d'accès](ch05-04-access-modifiers.md).

## Méthodes

Une méthode est une fonction dont le premier paramètre est son récepteur :

```v
struct Point {
    x int
    y int
}

fn (p Point) distance_sq() int {
    return p.x * p.x + p.y * p.y
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 3, y: 4}
    println(p.distance_sq())
    println(p)
}
```
```output
25
(3, 4)
```

Un récepteur valeur travaille sur une copie ; un récepteur `mut` peut modifier l'original. `str()` est spéciale : `println` et l'interpolation de chaînes l'appellent, c'est pourquoi `p` s'affiche `(3, 4)` au lieu du vidage de champs par défaut. Les détails, y compris les récepteurs pointeur, sont dans [Méthodes](ch05-02-methods.md).

## Structs imbriquées

L'imbrication place une struct dans une autre sans nom de champ. Les champs et méthodes du type interne sont promus vers le type externe :

```v
struct Point {
    x int
    y int
}

struct Circle {
    Point
    radius f64
}

fn main() {
    c := Circle{
        Point: Point{x: 0, y: 0}
        radius: 5.0
    }
    println('(${c.x}, ${c.y}) r=${c.radius}')
}
```
```output
(0, 0) r=5.0
```

C'est de la composition, pas de l'héritage : il n'y a pas de dispatch virtuel, et un `Circle` n'est pas un `Point`. Voir [Structs imbriquées](ch05-03-embedded-structs.md).

## Modificateurs d'accès

Les champs sont privés à leur module par défaut. `pub` rend un champ lisible depuis d'autres modules, et `pub mut` le rend lisible mais toujours modifiable seulement à l'intérieur du module parent :

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com'
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

La matrice complète, plus la visibilité des méthodes et des déclarations, est dans [Modificateurs d'accès](ch05-04-access-modifiers.md).

## Pour aller plus loin : une copie de struct est superficielle

Affecter une struct copie ses champs. Les champs scalaires sont copiés en entier, mais les champs tableau, map et chaîne sont des en-têtes pointant vers des données partagées, donc la copie partage ces données :

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
}
```
```output
1
[99, 2]
```

`h.inner.n` reste `1` (la struct interne a été copiée), tandis que `h.items` change (le tampon du tableau est partagé). C'est la même séparation valeur-contre-référence que pour les variables simples, décrite dans [Variables et mutabilité](ch03-01-variables.md).

Les déclarations de struct acceptent aussi des attributs qui changent la façon dont les littéraux sont construits ou dont le type est disposé. Les plus courants sont `@[required]` (un champ doit être défini dans chaque littéral), `@[params]` (un argument struct final peut être omis), `@[noinit]` (le type ne peut pas être construit hors de son module) et `@[packed]` (aucun remplissage entre les champs, pour l'interop C). Chacun est démontré dans [Définir des structs](ch05-01-defining-structs.md).

## Dans ce chapitre

| Page | Ce qu'elle couvre |
|---|---|
| [Définir des structs](ch05-01-defining-structs.md) | Déclarations, littéraux, valeurs par défaut, syntaxe de mise à jour, attributs |
| [Méthodes](ch05-02-methods.md) | Récepteurs, `str()`, récepteurs pointeur, chaînage |
| [Structs imbriquées](ch05-03-embedded-structs.md) | Promotion des champs et méthodes, conflits de noms |
| [Modificateurs d'accès](ch05-04-access-modifiers.md) | `pub`, `mut`, `pub mut`, frontières de modules |
| [Struct Internals](ch05-06-struct-internals.md) | |

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `p.x = 5` sur un champ déclaré `x int` | `` field `x` of struct `Point` is immutable `` | Déclarez le champ sous `mut:` et la variable `mut` |
| Modifier un champ via une variable non `mut` | La variable est immuable | Écrivez `mut p := ...` |
| Croire qu'une copie de struct copie profondément les tableaux | Les deux copies partagent le tampon du tableau | Clonez le champ : `h2.items = h.items.clone()` |
| Traiter l'imbrication comme de l'héritage | Un `Circle` n'est pas accepté là où un `Point` est attendu | Passez `c.Point`, ou utilisez une interface |
| Littéral positionnel après réordonnancement des champs | Les valeurs atterrissent dans les mauvais champs, ou erreur de type | Utilisez des champs nommés : `Point{x: 1, y: 2}` |

## Exercices

1. Modélisez un `Book` avec `title`, `author` et un champ `tags []string`, puis affichez-le avec une méthode `str()`.
2. Donnez à une struct `Counter` une méthode `increment()` avec un récepteur `mut` et appelez-la trois fois.
3. Imbriquez une struct `Timestamp` dans une `Note`, puis appelez la méthode promue à travers la `Note`.

## Suivant

[Chapitre 6 : Enums et types somme](ch06-enums-and-sum-types.md)
