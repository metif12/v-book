# Références

Une référence - écrite `&T` - est une valeur qui pointe vers une autre valeur. Elle a deux usages quotidiens : éviter de copier de grosses données, et permettre à une fonction de modifier la valeur de son appelant.

## Adresses et déréférencement

`&x` est l'adresse de `x` ; `*p` lit la valeur à l'adresse `p` :

```v
struct Point {
    x int
    y int
}

fn main() {
    x := 42
    p := &x
    println(*p)      // * reads through the pointer
    pt := Point{x: 1, y: 2}
    q := &pt
    println(q.x)     // fields are dereferenced automatically
    println((*q).y)  // the explicit form
}
```
```output
42
1
2
```

`p` est un `&int` et `q` est un `&Point`. Le type dit ce qu'il y a de l'autre côté.

## Références comme paramètres

Un paramètre pointeur évite de copier une grosse struct. Pour modifier la valeur derrière, il faut marquer `mut` à la fois le paramètre et l'argument :

```v
struct Counter {
mut:
    n int
}

fn bump(mut c &Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut &c)
    println(c.n)
}
```
```output
1
```

La forme habituelle est la même idée sans écrire `&` au site d'appel : un paramètre de struct `mut` est de toute façon passé par référence :

```v
struct Counter {
mut:
    n int
}

fn bump(mut c Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut c)
    println(c.n)
}
```
```output
1
```

`mut` n'est autorisé que pour les tableaux, interfaces, maps, pointeurs, structs et leurs alias. Un nombre ne peut pas être passé mutable - renvoyez la nouvelle valeur :

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

## Les tableaux sont déjà apparentés à des références

Une variable tableau contient un en-tête pointant vers son tampon, donc une fonction avec un paramètre tableau `mut` modifie les éléments de l'appelant :

```v
fn modify(mut arr []int) {
    arr << 42
}

fn main() {
    mut data := [1, 2, 3]
    modify(mut data)
    println(data)
}
```
```output
[1, 2, 3, 42]
```

## Méthodes avec récepteur pointeur

Les méthodes sont des fonctions avec un récepteur ; `mut` sur le récepteur fonctionne de la même façon (voir [Structs](ch05-structs.md)) :

```v
struct Counter {
mut:
    n int
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{}
    c.inc()
    println(c.n)
}
```
```output
1
```

## Durées de vie : une référence ne doit pas survivre à sa valeur

Une référence n'est valide que tant que la valeur pointée est vivante. Renvoyer l'adresse d'une variable locale est un bug - la frame a disparu quand l'appelant la lit :

```v ignore
fn bad() &int {
    x := 42
    return &x // the frame dies: this address is stale
}
```

V n'a pas d'annotations de durée de vie à la Rust ; il vérifie ce qu'il peut à la compilation, et le reste est de votre responsabilité.

## Pour aller plus loin

- L'adresse d'une locale est une adresse de pile. `&x` est autorisé en code sûr, mais la stocker au-delà de la vie de la variable ne l'est pas.
- L'arithmétique de pointeurs (`p + 1`) n'est disponible que dans `unsafe` - voir [Chapitre 12 : Fonctionnalités avancées](ch12-advanced-features.md).
- L'interop C échange des pointeurs bruts (`voidptr`) à travers la frontière ; les règles pour les garder vivants sont dans [Interop C](ch15-c-interop.md).

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `fn f(mut x int)` | Erreur de compilation : les arguments mutables ne sont autorisés que pour les tableaux, interfaces, maps, pointeurs, structs ou leurs alias | Renvoyez la nouvelle valeur |
| `bump(c)` pour `fn bump(mut c Counter)` | Erreur de compilation : l'argument n'est pas mutable | Appelez `bump(mut c)` |
| Lire à travers un pointeur obsolète | Comportement indéfini | Gardez le propriétaire vivant |
| Croire que `&` copie | Il pointe ; il ne clone pas | Utilisez `.clone()` pour une copie |

## Référence

| Forme | Signification |
|---|---|
| `&x` | Adresse de `x` |
| `p := &T{}` | Pointeur vers une nouvelle valeur de struct |
| `*p` | La valeur vers laquelle `p` pointe |
| `p.field` | Accès au champ à travers un pointeur (déréférencement automatique) |
| `fn f(x &T)` | Lire à travers un pointeur |
| `fn f(mut x &T)` + `f(mut &x)` | Modifier à travers un pointeur |
| `fn f(mut x T)` + `f(mut x)` | La façon habituelle de modifier un argument struct |

## Exercices

1. Écrivez `fn swap(mut a int, mut b int)` - puis expliquez pourquoi cela ne compile pas, et écrivez plutôt `swap(a int, b int) (int, int)`.
2. Faites une struct `Counter` avec des méthodes `inc()` et `reset()` et appelez les deux.
3. Prédisez ce qu'affiche `println(*q)` pour un `&Point` - puis vérifiez.

## Suivant

[Memory Internals](ch04-05-memory-internals.md)
