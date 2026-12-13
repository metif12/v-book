# Chapitre 10 : Génériques

Les génériques vous permettent d'écrire du code qui fonctionne avec n'importe quel type. Un paramètre de type - le `T` dans `[T]` - représente un type concret choisi par l'appelant, donc une seule définition de `Stack` sert `Stack[int]`, `Stack[string]` et tout autre type d'élément sans renoncer au typage statique.

V résout les génériques à la compilation. Pour chaque type que vous utilisez, le compilateur produit une version concrète du code - la sortie C d'un programme qui appelle `max[int]` et `max[f64]` contient deux fonctions distinctes, une par type.

## Les bases

Une fonction générique déclare ses paramètres de type entre crochets :

```v
fn max[T](a T, b T) T {
    return if a > b { a } else { b }
}

fn main() {
    println(max(3, 7))
    println(max(3.14, 2.71))
    println(max('apple', 'pear'))
    println(max[int](3, 7))
}
```
```output
7
3.14
pear
7
```

`T` est inféré à partir des arguments, donc `max(3, 7)` est `max[int]`. Vous pouvez aussi nommer le type explicitement : `max[int](3, 7)`.

## Structs génériques

Une struct peut aussi porter des paramètres de type, et les méthodes les répètent :

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) pop() ?T {
    if s.items.len == 0 {
        return none
    }
    return s.items.pop()
}

fn main() {
    mut s := Stack[int]{}
    s.push(1)
    s.push(2)
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
}
```
```output
2
1
-1
```

Le type d'élément doit être écrit au site de construction : `Stack{}` ne peut pas inférer `T` à partir de rien.

Une struct peut avoir plusieurs paramètres, et une méthode les voit tous :

```v
struct Pair[A, B] {
    first  A
    second B
}

fn (p Pair[A, B]) describe() string {
    return '${p.first} and ${p.second}'
}

fn main() {
    p := Pair[int, string]{first: 1, second: 'one'}
    println(p.describe())
}
```
```output
1 and one
```

## Ce qu'un paramètre de type peut faire

V n'a pas de syntaxe de contraintes : `fn sum[T: int]` est une erreur de syntaxe. À la place, `T` peut faire tout ce que les types avec lesquels vous l'instanciez prennent en charge :

- Opérateurs : `>` fonctionne pour `int`, `f64` et `string`, donc `max[T]` fonctionne pour eux. Une struct sans `>` échoue à l'instanciation.
- Méthodes : une fonction générique peut appeler une méthode sur `T` si chaque type avec lequel elle est appelée la possède :

```v
struct User {
    name string
}

fn (u User) hello() string {
    return 'hi ${u.name}'
}

fn greet[T](x T) string {
    return x.hello()
}

fn main() {
    println(greet(User{name: 'V'}))
}
```
```output
hi V
```

- Conversions et réflexion : `T(0)` convertit un littéral (pour les types numériques), et `T.name` est le nom du type à la compilation :

```v
fn sum[T](items []T) T {
    mut total := T(0)
    for item in items {
        total += item
    }
    return total
}

fn describe[T](x T) string {
    return '${T.name}: ${x}'
}

fn main() {
    println(sum([1, 2, 3]))
    println(sum([1.0, 2.0, 3.0]))
    println(describe(1))
    println(describe('hi'))
}
```
```output
6
6.0
int: 1
string: hi
```

- Branches à la compilation : `$if T is int` est résolu par instanciation :

```v
fn kind[T](x T) string {
    $if T is int {
        return 'int ${x}'
    } $else $if T is string {
        return 'string ${x}'
    } $else {
        return 'other'
    }
}

fn main() {
    println(kind(1))
    println(kind('hi'))
    println(kind(1.5))
}
```
```output
int 1
string hi
other
```

## Pour aller plus loin

**L'inférence part des arguments, pas du côté gauche.** `Stack{}` échoue avec « could not infer generic type `T` in generic struct `Stack[T]` » ; écrivez `Stack[int]{}`.

**Les fonctions génériques se composent.** Une fonction peut prendre une autre fonction, et les paramètres de type circulent :

```v
fn map_items[T, U](items []T, f fn (T) U) []U {
    mut out := []U{cap: items.len}
    for item in items {
        out << f(item)
    }
    return out
}

fn main() {
    println(map_items([1, 2, 3], fn (x int) string { return 'n${x}' }))
}
```
```output
['n1', 'n2', 'n3']
```

**Les aides génériques de map ont besoin de deux paramètres.** Le type de clé et celui de valeur sont indépendants :

```v
fn get_or[K, V](m map[K]V, key K, fallback V) V {
    return m[key] or { fallback }
}

fn main() {
    m := {
        'a': 1
        'b': 2
    }
    println(get_or(m, 'a', 0))
    println(get_or(m, 'z', 0))
}
```
```output
1
0
```

**Les méthodes peuvent ajouter leur propre paramètre.** Le `T` du récepteur et le `U` de la méthode sont séparés :

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) map[U](f fn (T) U) []U {
    mut out := []U{}
    for item in s.items {
        out << f(item)
    }
    return out
}

fn main() {
    mut s := Stack[int]{}
    s.push(2)
    s.push(3)
    println(s.map(fn (x int) string { return x.str() }))
}
```
```output
['2', '3']
```

**Les structs génériques peuvent contenir des options**, ce qui est la façon dont un conteneur exprime un emplacement vide :

```v
struct Box[T] {
    value ?T
}

fn main() {
    b := Box[int]{}
    println(b.value or { -1 })
    c := Box[int]{value: 5}
    println(c.value or { -1 })
}
```
```output
-1
5
```

**D'autres formes génériques existent** : interfaces (`interface Speaker[T]`), alias de types somme (`type Value[T] = Foo | Bar`), et alias simples (`type List[T] = []T`) :

```v
type List[T] = []T

fn main() {
    x := List[int]([7, 8])
    println(x[0])
}
```
```output
7
```

**La réflexion sur une struct générique** est disponible à la compilation :

```v
struct User {
    name string
    age  int
}

fn fields[T](x T) {
    $for field in T.fields {
        println(field.name)
    }
}

fn main() {
    fields(User{name: 'V', age: 3})
}
```
```output
name
age
```

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `Stack{}` | Erreur de compilation : could not infer generic type `T` | `Stack[int]{}` |
| `fn f[T: int]` | Erreur de syntaxe : unexpected token `:` | V n'a pas de contraintes ; utilisez les opérations dont vous avez besoin |
| `a > b` sur une struct `T` | Erreur de compilation à l'instanciation | Donnez l'opération au type, ou utilisez un autre type |
| Appeler `x.hello()` sur un `T` sans `hello()` | Erreur de compilation à l'instanciation | Ne passez que des types qui l'implémentent |
| Oublier le type à un littéral de struct | Erreur d'inférence | Écrivez `Stack[int]{}` |

## Référence

| Forme | Signification |
|---|---|
| `fn f[T](x T) T` | Une fonction générique |
| `f[int](x)` | Instanciation explicite |
| `struct S[T] { }` | Une struct générique |
| `S[int]{}` | L'instancier |
| `fn (s S[T]) m() T` | Une méthode sur une struct générique |
| `fn (s S[T]) m[U](...)` | Une méthode avec son propre paramètre |
| `interface I[T] { }` | Une interface générique |
| `type L[T] = []T` | Un alias générique |
| `T(0)`, `sizeof(T)`, `T.name` | Opérations dans du code générique |
| `$if T is int { }` | Branche de type à la compilation |
| `$for field in T.fields { }` | Réflexion sur les champs à la compilation |

## Exercices

1. Écrivez `min[T]` et appelez-la avec des valeurs `int`, `f64` et `string`.
2. Écrivez une `Queue[T]` générique avec `push` et `pop() ?T`, et videz-la jusqu'à ce qu'elle renvoie `none`.
3. Écrivez `contains[T](items []T, x T) bool` en utilisant `==`. Avec quels types peut-on l'appeler, et pourquoi ?
