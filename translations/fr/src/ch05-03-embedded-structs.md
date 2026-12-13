# Structs imbriquées

L'imbrication place une struct dans une autre sans nom de champ. Les champs et méthodes de la struct interne sont promus vers la struct externe, ce qui est la façon dont V exprime les relations « a un » sans héritage : un `Circle` a un `Point` et un rayon, et peut utiliser les champs du point directement.

## Imbriquer une valeur

Écrivez le nom du type seul sur une ligne à l'intérieur de la struct externe :

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        Name: Name{
            first: 'Ada'
            last:  'Lovelace'
        }
        age:   36
    }
    // Promoted fields: they are read as if they were declared on Person.
    println('${p.first} ${p.last}, ${p.age}')
    println(p.Name.first)
}
```
```output
Ada Lovelace, 36
Ada
```

Le champ imbriqué garde son nom de type, donc `p.Name.first` reste toujours disponible comme forme explicite. C'est la promotion qui permet d'écrire `p.first`.

## Initialiser les champs promus

Un littéral peut définir directement les noms promus au lieu de construire la struct interne à la main :

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        first: 'Ada'
        last:  'Lovelace'
        age:   36
    }
    println(p)
}
```
```output
Person{
    Name: Name{
        first: 'Ada'
        last: 'Lovelace'
    }
    age: 36
}
```

Les deux styles sont valides ; la forme explicite `Name: Name{...}` est plus claire quand plusieurs structs imbriquées partagent des noms de champs.

## Imbriquer pour les méthodes

La raison courante d'imbriquer est la promotion de méthodes. Un petit type réutilisable apporte son comportement avec lui :

```v
struct Timestamp {
    created_at i64
}

fn (t Timestamp) age_seconds(now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(note.age_seconds(160))
    println(note.text)
}
```
```output
60
buy milk
```

`Note` a son propre `text` et `age_seconds` venu de `Timestamp`, sans rien déclarer.

## Résoudre un conflit de noms

Quand deux types imbriqués exposent le même nom, la référence est ambiguë et le compilateur la refuse :

```v ignore
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.value) // error: ambiguous field `value`
}
```

La correction est d'être explicite au point d'utilisation :

```v
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.Alpha.value)
    println(o.Beta.value)
}
```
```output
from Alpha
from Beta
```

Un champ déclaré sur la struct externe elle-même l'emporte sur un unique champ imbriqué du même nom :

```v
struct Base {
    value string = 'base'
}

struct Outer {
    Base
    value string = 'outer'
}

fn main() {
    o := Outer{}
    println(o.value)
    println(o.Base.value)
}
```
```output
outer
base
```

## Pour aller plus loin

### Une méthode externe écrase une méthode promue

Si le type externe déclare une méthode du même nom qu'une méthode du type imbriqué, celle du type externe l'emporte pour les appels directs. La méthode imbriquée reste accessible via le nom du champ :

```v
struct Base {
mut:
    n int
}

fn (mut b Base) bump() {
    b.n++
}

fn (b Base) describe() string {
    return 'Base(${b.n})'
}

struct Child {
    Base
    name string
}

fn (c Child) describe() string {
    return 'Child ${c.name} / ${c.Base.describe()}'
}

fn main() {
    mut c := Child{
        Base: Base{n: 1}
        name: 'x'
    }
    c.bump()
    println(c.n)
    println(c.describe())
    println(c.Base.describe())
}
```
```output
2
Child x / Base(2)
Base(2)
```

`c.bump()` est la méthode promue, `c.describe()` est celle de `Child`, et `c.Base.describe()` est celle de la struct imbriquée.

### Entre modules, les membres exportés sont promus

Imbriquer une struct `pub` d'un autre module promeut ses champs `pub` et ses méthodes `pub`, donc le type externe peut les utiliser comme les siens :

```v ignore
// in module geo
pub struct Name {
pub:
    first string
}

pub fn (n Name) full() string {
    return n.first
}

// in main
import geo

struct Person {
    geo.Name
    age int
}

fn main() {
    p := Person{
        Name: geo.Name{first: 'Ada'}
        age:  36
    }
    println(p.first)    // promoted pub field
    println(p.full())   // promoted pub method
}
```

### L'imbrication n'est pas l'héritage

Une struct imbriquée est une valeur à l'intérieur d'une struct, pas une classe de base. Il n'y a pas de dispatch virtuel : un appel de méthode sur une valeur imbriquée exécute la méthode propre à cette valeur. Et une `Note` ne peut pas être passée là où un `Timestamp` est attendu - passez `note.Timestamp` à la place :

```v
struct Timestamp {
    created_at i64
}

fn age(t Timestamp, now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(age(note.Timestamp, 160))
}
```
```output
60
```

Si vous avez besoin de polymorphisme - une fonction acceptant plusieurs types - utilisez plutôt une interface ou un type somme ; voir [Chapitre 6](ch06-enums-and-sum-types.md).

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `o.value` avec deux champs `value` imbriqués | `` ambiguous field `value` `` | Qualifiez : `o.Alpha.value` |
| Croire que les champs promus font un sous-type | Une `Note` n'est pas un `Timestamp` | Passez `note.Timestamp` |
| Oublier d'initialiser la struct imbriquée | Elle reçoit sa valeur zéro | Définissez `Name: Name{...}` ou les champs promus |
| Croire qu'une méthode externe est écrasée virtuellement | La méthode externe l'emporte simplement par son nom | Appelez `c.Base.describe()` pour celle de la struct interne |

## Référence

| Forme | Signification |
|---|---|
| `struct Outer { Inner }` | Imbrique `Inner` comme valeur |
| `Outer{Inner: Inner{...}}` | Initialise la valeur imbriquée explicitement |
| `Outer{field: ...}` | Initialise directement les champs promus |
| `o.field` | Accès à un champ promu |
| `o.Inner.field` | Accès explicite au champ |
| `o.method()` | Appel de méthode promue ou écrasée |
| `o.Inner.method()` | Appelle explicitement la méthode du type imbriqué |

## Exercices

1. Imbriquez un `Rect` dans un `Frame` et montrez une méthode promue sur le `Frame`.
2. Écrivez deux structs qui imbriquent toutes deux `Timestamp`, et appelez `age_seconds` sur chacune.
3. Créez un conflit de noms volontaire et corrigez-le en étant explicite au site d'appel.

## Suivant

[Modificateurs d'accès](ch05-04-access-modifiers.md)
