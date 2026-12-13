# Visibilité

Un module est une frontière, et la visibilité décide de ce qui la traverse. V cache tout par défaut : une déclaration n'est utilisable qu'à l'intérieur de son propre module jusqu'à ce que vous la marquiez `pub`. Ce défaut est délibéré - la surface d'un module reste petite sauf si son auteur l'ouvre - et le compilateur l'impose à chaque site d'utilisation.

## Les bases

Commencez par un petit module de bibliothèque et un programme qui l'importe :

```v ignore
// lib/lib.v
module lib

pub const version = '1.0'

pub fn answer() int {
    return helper()
}

fn helper() int {
    return 42
}
```

```v ignore
// main.v
import lib

fn main() {
    println(lib.answer())   // OK: answer is pub
    println(lib.version)    // OK: version is pub
    // println(lib.helper()) // error: function `lib.helper` is private
}
```

`helper` s'exécute quand même - `answer` l'appelle à l'intérieur du module - mais le code hors de `lib` ne peut pas la nommer.

### Les types ont aussi une visibilité

```v ignore
// lib/lib.v
module lib

pub struct User {
pub:
    name string
}

struct Session {
    token string
}

pub enum Role {
    admin
    guest
}

enum Secret {
    one
}
```

Depuis `main`, `lib.User` et `lib.Role` sont utilisables ; `lib.Session` et `lib.Secret` ne le sont pas :

```v ignore
import lib

fn main() {
    u := lib.User{name: 'Ada'}
    println(u.name)
    println(lib.Role.admin)
    // s := lib.Session{}  // error: struct `lib.Session` was declared as private
    // println(lib.Secret.one) // error: enum `lib.Secret` is private
}
```

### Méthodes

Une méthode est une fonction avec un récepteur, donc elle prend `pub` comme n'importe quelle autre :

```v ignore
module lib

pub struct Counter {
mut:
    n int
}

pub fn (mut c Counter) inc() {
    c.n++
}

fn (c Counter) reset() {
    // private: only lib can call this
}
```

Depuis un autre module, `inc` est appelable et `reset` ne l'est pas (`method 'lib.Counter.reset' is private`).

### Champs

Les champs de struct ont leur propre visibilité, indépendante de celle de la struct. Les modificateurs sont des en-têtes de section ou des préfixes en ligne :

```v
struct Account {
mut:
    balance int
pub:
    owner string
pub mut:
    note string
}

fn main() {
    mut a := Account{
        balance: 10
        owner:   'Ada'
        note:    'first'
    }
    a.balance += 5
    a.note = 'second'
    println('${a.owner} ${a.balance} ${a.note}')
}
```
```output
Ada 15 second
```

À l'intérieur du module propriétaire, chaque champ est atteignable. Depuis un autre module, la même struct se lit très différemment :

| Modificateur de champ | Même module | Autre module |
|---|---|---|
| (aucun) | lecture + écriture | aucun accès |
| `mut` | lecture + écriture | aucun accès |
| `pub` | lecture + écriture | lecture |
| `pub mut` | lecture + écriture | lecture + écriture |

Deux lignes surprennent les gens :

- `pub` est public mais **en lecture seule** hors du module. Y affecter une valeur échoue avec `field 'b' of struct 'lib.Mixed' is immutable`.
- `pub mut` est public **et modifiable** hors du module. Ce n'est pas « mutable uniquement dans le module parent ».

Les littéraux de struct suivent les mêmes règles. Depuis un autre module, vous pouvez définir les champs `pub` et `pub mut`, mais nommer un champ privé échoue avec `cannot access private field 'a' on 'lib.Mixed'`.

## Pour aller plus loin

- **La visibilité est par module, pas par fichier.** Deux fichiers de `lib/` partagent l'accès. Une fonction privée dans `lib.v` est appelable depuis `other.v` du même répertoire.
- **`v doc` est la vue de l'API.** `v doc lib` n'affiche que les déclarations exportées : constantes, fonctions, types, champs et méthodes publics. Si quelque chose manque à cette sortie, les autres modules ne peuvent pas l'utiliser.
- **Les erreurs nomment le chemin du module.** Les messages incluent le chemin complet, comme `function 'modC.lib.priv_fn' is private`, ce qui est précis mais verbeux.
- **Le `pub` du type est séparé du `pub` de ses champs.** Une struct publique avec des champs privés est normale : les appelants peuvent la détenir et la passer, mais seul votre module peut lire ou écrire l'état caché.
- **Les alias de type sont transparents.** En 0.5.3, un `type Alias = string` non exporté se résout encore depuis un autre module, car l'alias est remplacé par son type sous-jacent. Marquez-le `pub` quand même : `v doc` omet un alias privé, donc il ne fait pas partie de l'API documentée.
- **Préférez les méthodes aux champs `pub mut`.** Un champ public mutable laisse tout importateur casser vos invariants. Un champ privé plus des méthodes `pub fn` gardent les vérifications au même endroit.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Appeler une fonction privée depuis un autre module | `function 'lib.priv_fn' is private` | Marquez-la `pub`, ou exposez un wrapper public |
| Lire une constante privée | `constant 'lib.priv_c' is private` | Ajoutez `pub` |
| Utiliser une struct privée | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | Déclarez-la `pub struct` |
| Lire un champ privé | `field 'lib.Mixed.a' is not public` | Marquez le champ `pub` |
| Écrire dans un champ `pub` | `field 'b' of struct 'lib.Mixed' is immutable` | Utilisez `pub mut` ou une méthode setter |
| Croire que `mut` exporte un champ | Les autres modules ne le voient toujours pas | Utilisez `pub mut` |
| Nommer un champ privé dans un littéral | `cannot access private field 'a' on 'lib.Mixed'` | Utilisez une fonction constructeur |
| Appeler une méthode privée | `method 'lib.PubStruct.priv_method' is private` | Ajoutez `pub` à la méthode |

## Référence

| Déclaration | Visible hors du module ? |
|---|---|
| `fn f()` | Non |
| `pub fn f()` | Oui |
| `const c = 1` | Non |
| `pub const c = 1` | Oui |
| `struct S {}` | Non |
| `pub struct S {}` | Oui |
| `enum E {}` / `pub enum E {}` | Non / Oui |
| `type A = int` / `pub type A = int` | L'alias se résout dans les deux cas ; `pub` le documente |
| `fn (s S) m()` | Non |
| `pub fn (s S) m()` | Oui |

## Exercices

1. Construisez un module `bank` avec un champ `balance` privé et des méthodes publiques `balance()` et `deposit()`. Essayez de changer le solde depuis `main` et lisez l'erreur.
2. Ajoutez un champ `pub` et un champ `pub mut` à la même struct. Depuis un autre module, découvrez lequel vous pouvez affecter et lequel vous ne pouvez pas.
3. Lancez `v doc` sur votre module et comparez sa sortie avec la source. Quelles déclarations ont disparu ?

## Suivant

[VPM](ch07-03-vpm.md)
