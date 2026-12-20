# Struct Internals

## Afficher et comparer

`println` affiche une struct champ par champ, et deux structs du même type se comparent avec `==` :

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

Une struct avec une méthode `str()` s'affiche à travers elle - voir [Méthodes](ch05-02-methods.md).

## Pour aller plus loin

### Une affectation de struct copie les champs, pas les données derrière

Les structs sont des types valeur : `b := a` copie chaque champ. Pour les champs scalaires c'est une copie complète, mais les champs tableau, map et chaîne sont des en-têtes pointant vers des données partagées, donc la copie aliase le même tampon :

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
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

`h.inner.n` reste `1`, mais `h.items` change aussi. Clonez le champ tableau quand la copie doit être indépendante : `h2.items = h.items.clone()`.

### Disposition et attributs

Les champs de struct sont remplis pour l'alignement, ce qui est généralement souhaitable et parfois à éviter quand la struct franchit la frontière vers C :

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]` retire le remplissage (`5` octets au lieu de `8` ici). Utilisez-le pour les formats binaires et l'interop C, où la disposition fait partie du contrat.

Un champ d'un octet s'écrit `u8` : `byte` n'est pas un type dans le V actuel, donc `b byte` échoue avec une erreur de type inconnu.

Un nom de champ peut être un mot-clé comme `type` - il est accepté en position de champ :

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

`@[noinit]` sur une struct bloque tous les littéraux depuis l'extérieur de son module, donc le seul moyen d'obtenir une valeur est une fonction fabrique. C'est ainsi qu'une bibliothèque impose un invariant à la construction :

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `p.x = 5` sur un champ déclaré `x int` | `` field `x` of struct `Point` is immutable `` | Déclarez le champ sous `mut:` et la variable `mut` |
| Oublier un champ marqué `@[required]` | `` field `Request.id` must be initialized `` | Définissez-le dans le littéral |
| Littéral positionnel après réordonnancement des champs | Les valeurs atterrissent dans les mauvais champs, ou erreur de type | Utilisez des champs nommés |
| Croire qu'une copie de struct copie profondément les tableaux | Les deux copies partagent le tampon du tableau | Clonez le champ explicitement |
| Appeler une fonction `@[params]` sans aucun champ | Ne marche qu'avec `@[params]` ; sinon `` expected 1 argument, but got 0 `` | Ajoutez l'attribut ou passez un champ |
| Croire que `@[packed]` est gratuit | La disposition est exactement la taille des champs, sans remplissage d'alignement | Utilisez-le seulement pour des données sensibles à la disposition |

## Référence

| Forme | Signification |
|---|---|
| `T{field: value}` | Littéral nommé |
| `T{value1, value2}` | Littéral positionnel, ordre de déclaration |
| `T{}` | Chaque champ à sa valeur par défaut ou zéro |
| `&T{...}` | Une référence vers une valeur de struct ; l'expression a le type `&T` |
| `...other` | Copie chaque champ de `other`, puis écrase |
| `@[required]` | Le champ doit être défini dans chaque littéral |
| `@[params]` | L'argument struct final peut être omis |
| `@[noinit]` | Aucun littéral hors du module déclarant |
| `@[packed]` | Aucun remplissage entre les champs |
| `struct { ... }` | Type de struct anonyme |

## Exercices

1. Modélisez un rectangle avec `width` et `height`, donnez-lui une valeur par défaut de `1`, et affichez deux instances qui diffèrent d'un champ.
2. Écrivez `fn birthday(u User) User` avec la syntaxe de mise à jour, puis affichez l'utilisateur ancien et le nouveau.
3. Marquez un champ `@[required]`, confirmez que le littéral vide échoue, puis construisez-en un valide.

## Next

[Chapitre 6 : Enums et types somme](ch06-enums-and-sum-types.md)
