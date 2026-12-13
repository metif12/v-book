# Modificateurs d'accès

V cache tout par défaut. Vous ouvrez exactement ce que vous voulez partager, à deux niveaux : les déclarations entières, et les champs de struct individuels.

## Les déclarations sont privées à leur module

Une fonction, struct, enum, constante ou type n'est visible qu'à l'intérieur de son propre module à moins d'être marqué `pub` :

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

Une fonction publique peut renvoyer un type privé : l'appelant peut utiliser la valeur et ses champs publics sans nommer le type. Voir [Système de modules](ch07-01-module-system.md) pour la disposition des modules.

## Champs de struct : cinq options

Les champs de struct sont privés et immuables par défaut. `pub` et `mut` changent cela, en en-tête de section ou en ligne devant un seul champ :

```v
struct Foo {
    a int // private immutable (default)
mut:
    b int // private mutable
    c int // several fields can share one section
pub:
    d int // public immutable (readonly)
pub mut:
    e int // public and mutable
}
```

Les modificateurs en ligne préservent l'ordre de déclaration :

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

Un modificateur en ligne ne s'applique qu'à ce champ (ou groupe séparé par des virgules) ; les champs suivants reviennent aux règles de la section.

## Ce que permet chaque combinaison

| Modificateur de champ | Même module | Autre module |
|---|---|---|
| (aucun) | lecture | aucun accès |
| `mut` | lecture + écriture | aucun accès |
| `pub` | lecture | lecture |
| `pub mut` | lecture + écriture | lecture + écriture |
| `__global` | lecture + écriture | lecture + écriture |

Un champ n'est modifiable que s'il est `mut` ou `pub mut` (ou `__global`) : déclarer la *variable* `mut` ne suffit pas. `pub` seul est en lecture seule partout, même à l'intérieur de son propre module.

`__global` est volontairement laid - c'est une trappe d'échappement pseudo-globale et elle n'est pas recommandée.

## Un exemple travaillé

Tout ce qui suit est un seul module, donc chaque champ est atteignable :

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
    u.email = 'b@example.com' // writable here: same module
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

Depuis un autre module, la même struct se lit différemment :

```v ignore
import app

fn main() {
    mut u := app.User{name: 'Alice', age: 30, email: 'a@example.com'}
    println(u.age)   // OK: pub
    println(u.email) // OK: pub mut is readable outside
    u.email = 'x'    // OK: pub mut is also writable outside
    // println(u.name) // error: private field
}
```

## Les méthodes ont aussi une visibilité

Une méthode est `pub` comme n'importe quelle fonction :

```v
struct Account {
mut:
    balance int
}

pub fn (a Account) balance() int {
    return a.balance
}

fn (mut a Account) deposit(n int) {
    a.balance += n
}

fn main() {
    mut a := Account{}
    a.deposit(10)
    println(a.balance())
}
```
```output
10
```

## Pour aller plus loin

- La visibilité est vérifiée par module, pas par fichier : deux fichiers d'un même module partagent l'accès.
- Le `pub` de la struct est distinct du `pub` de ses champs - une struct publique peut avoir des champs privés.
- Les champs privés restent initialisables depuis l'intérieur du module avec un littéral de struct ; dehors, le littéral ne peut pas les nommer.
- Le V récent autorise aussi les modificateurs de champ en ligne (`pub mut d int`), que vfmt préserve.

## Erreurs courantes

| Erreur | Pourquoi | Correction |
|---|---|---|
| `u.name` depuis un autre module | Les champs privés sont réservés au module | Ajoutez une méthode publique |
| La struct est `pub`, pas les champs | Les champs ont leur propre visibilité | Marquez aussi les champs |
| Croire que `mut` exporte un champ | `mut` est privé au module | Utilisez `pub mut` |
| Écrire dans un champ `pub` | `pub` est en lecture seule partout | Utilisez `pub mut` |

## Exercices

1. Définissez une `BankAccount` dont le solde est privé, avec des méthodes `pub` `balance()` et `deposit()`.
2. Expliquez ce que `pub` sur une struct expose et n'expose pas.
3. Pourquoi `__global` s'écrit-il ainsi ?

## Suivant

[Chapitre 6 : Enums et types somme](ch06-enums-and-sum-types.md)
