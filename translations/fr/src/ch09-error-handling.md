# Chapitre 9 : Gestion des erreurs

Dans la plupart des langages, un échec est une exception : elle déroule la pile et peut atterrir n'importe où. En V, un échec est une valeur, et l'appelant doit s'en occuper. Il y a deux formes :

- **Option** `?T` - soit un `T`, soit `none`. Utilisez-la quand la seule réponse utile est « il n'y a rien ».
- **Result** `!T` - soit un `T`, soit une erreur. Utilisez-la quand quelque chose s'est mal passé et que l'appelant peut vouloir savoir pourquoi.

Le compilateur suit les deux, donc vous ne pouvez pas utiliser la valeur d'un appel qui échoue sans la gérer ou la propager. Ce chapitre couvre les deux types, le bloc `or` qui les gère, et comment définir vos propres types d'erreur. Ses trois sections entrent dans chaque partie en détail.

## Les bases

Une fonction option renvoie une valeur ou `none` :

```v
struct User {
    id   int
    name string
}

fn find_user(id int) ?User {
    if id == 0 {
        return none
    }
    return User{id: id, name: 'Alice'}
}

fn main() {
    user := find_user(0) or {
        println('User not found')
        return
    }
    println(user.name)
}
```
```output
User not found
```

Une fonction résultat renvoie une valeur ou une erreur :

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

## Deux formes, une idée

| | Option `?T` | Result `!T` |
|---|---|---|
| Valeur de succès | le `T` | le `T` |
| Valeur d'échec | `none` | un `IError` |
| Propagé avec | `?` | `!` |
| Géré avec | `or { }`, garde `if` | `or { }`, garde `if` |

La syntaxe de gestion est la même pour les deux. Ce qui diffère, c'est la valeur d'échec : `none` ne porte aucune information, une erreur porte un message et un code.

## Gérer un échec

`or { }` est la bête de somme. Le bloc ne s'exécute qu'en cas d'échec, et sa dernière expression est la valeur de repli :

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

Le bloc peut aussi quitter la fonction au lieu de produire une valeur :

- `or { return }` - abandonner, dans une fonction sans valeur de retour.
- `or { return none }` - transformer l'échec en `none`, dans une fonction `?T`.
- `or { return err }` - transmettre l'échec inchangé, dans une fonction `!T`.
- `or { panic(err) }` - avorter, quand l'échec n'est pas récupérable.

Une garde `if` déballe en cas de succès et donne à l'échec sa propre branche :

```v
import strconv

fn main() {
    if n := strconv.atoi('42') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
    if n := strconv.atoi('4x') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 42
bad: strconv.atoi: parsing "4x": invalid radix 10 character
```

## Propager

Dans une fonction option, `?` après un appel renvoie `none` vers le haut. Dans une fonction résultat, `!` renvoie l'erreur vers le haut :

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

```v
import strconv

fn double(s string) !int {
    n := strconv.atoi(s)!
    return n * 2
}

fn main() {
    println(double('21') or { -1 })
    println(double('x') or { -1 })
}
```
```output
42
-1
```

`?` ne propage qu'une option et `!` ne propage qu'un résultat. Le compilateur vérifie que l'appelant renvoie le type correspondant.

## Pour aller plus loin

- **`err` a une portée.** Elle n'existe que dans un bloc `or` ou dans la branche `else` d'une garde `if`. C'est un `IError`, avec `msg()` et `code()`.
- **`main` ne peut pas échouer.** `fn main() !` est une erreur de compilation (« function `main` cannot return values »), donc gérez le résultat dans `main`.
- **Les options ne sont pas des booléens.** `if x` où `x` est `?int` est une erreur de compilation ; utilisez `if x != none`, une garde `if`, ou `or`.
- **`match` ne déballe pas.** Dans `match opt { none { } else { } }`, la branche `else` contient encore l'option, pas la valeur.
- **Les canaux peuvent porter un échec.** `ch.close(error('producer stopped'))` fait que `<-ch or { }` expose cette erreur comme `err` une fois le tampon vidé.

Un échec que vous ne pouvez pas gérer est une erreur de programmation, et `panic` est l'outil approprié : un état impossible, un invariant cassé. Renvoyez une erreur pour tout ce dont un appelant pourrait raisonnablement se remettre : un fichier manquant, une mauvaise entrée, une requête échouée. Les entrées/sorties de la bibliothèque standard renvoient des erreurs ; réservez `panic` aux états qui ne devraient jamais arriver.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `x := f()` quand `f` renvoie `!T` ou `?T` | Erreur de compilation : l'appel doit avoir un bloc `or` ou `!`/`?` | Ajoutez `or { ... }` ou propagez |
| Jeter un résultat comme instruction | Avertissement : il devrait avoir un bloc `or` ou `!` | Gérez-le |
| `if x` où `x` est `?int` | Erreur de compilation : type non booléen `?int` utilisé comme condition de if | `if x != none`, ou une garde `if` |
| `or { none }` | Erreur de compilation : le bloc `or` doit fournir une valeur de type `T` | `or { return none }` |
| `r()?` sur un Result | Erreur de dépréciation : propagation d'un Result comme une Option | Utilisez `r()!` |
| `o()!` sur une Option | Erreur de compilation : pour propager un Result, l'appel doit renvoyer un Result | Utilisez `o()?` ou `or` |
| `fn main() !` | Erreur de compilation : `main` ne peut pas renvoyer de valeur | Gérez l'erreur dans `main` |
| Utiliser `err` hors de `or`/`else` | Nom indéfini | Déplacez le code dans le bloc |

## Référence

| Forme | Signification |
|---|---|
| `?T` | Option : un `T` ou `none` |
| `!T` | Result : un `T` ou un `IError` |
| `!` | Result sans valeur de succès |
| `none` | L'absence de valeur |
| `error('message')` | Une valeur d'erreur avec un message |
| `error_with_code('message', code)` | Une valeur d'erreur avec un message et un code |
| `x or { fallback }` | Déballe, ou exécute le bloc |
| `x?` | Propage `none` (l'appelant renvoie `?T`) |
| `x!` | Propage l'erreur (l'appelant renvoie `!T`) |
| `if x := f() { } else { }` | Déballe dans la branche de succès |
| `if x != none { }` | Vérifie une option, déballée dans la branche |
| `err` | L'échec dans `or`/`else` |
| `err.msg()`, `err.code()` | Le message et le code de l'erreur |

## Exercices

1. Écrivez `half(n int) ?int` qui renvoie `none` pour un `n` impair. Appelez-la une fois avec `or { 0 }` et une fois avec `or { return }`.
2. Écrivez `read_text(path string) !string` autour de `os.read_file`. Appelez-la avec `or { panic(err) }` et avec une chaîne de repli.
3. Appelez une fonction `!int` depuis une fonction `?int`. Lisez l'erreur du compilateur, puis corrigez avec `or { return none }`.

Le reste de ce chapitre couvre chaque pièce tour à tour : [Type Option](ch09-01-option-type.md), [Type Result](ch09-02-result-type.md), et [Erreurs personnalisées](ch09-03-custom-errors.md).
