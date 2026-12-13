# Type Result

Un résultat est une valeur qui peut porter un échec : `!T` est soit un `T`, soit une erreur. Contrairement à une exception, l'erreur est une valeur ordinaire renvoyée à l'appelant, donc rien ne déroule la pile et rien n'est jeté par-dessus votre code. Le compilateur vous force à la regarder.

## Les bases

Une fonction renvoyant `!T` renvoie soit une valeur, soit une erreur :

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

Le bloc `or` s'exécute en cas d'échec. Ici la branche d'échec affiche et se termine, donc le chemin de succès peut utiliser `n` directement.

## La valeur d'erreur

Dans un bloc `or`, l'échec est disponible sous le nom `err`, un `IError` avec un message et un code numérique :

```v
fn fail() !int {
    return error_with_code('quota exceeded', 429)
}

fn main() {
    fail() or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
429: quota exceeded
```

`error('message')` crée une erreur de code 0 ; `error_with_code` définit les deux. Les erreurs venant de la bibliothèque standard portent souvent un code aussi - une erreur `os` pour un fichier manquant a le code 2.

Un chemin d'échec réaliste, avec le message produit par l'analyseur :

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('4x') or {
        println('Failed to parse: ${err.msg()}')
        -1
    }
    println(n)
}
```
```output
Failed to parse: strconv.atoi: parsing "4x": invalid radix 10 character
-1
```

## Gérer un échec

Le bloc `or` peut produire la valeur de repli :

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

Il peut aussi quitter la fonction : `or { return err }` transmet l'échec inchangé, et `or { panic(err) }` avorte.

Une garde `if` déballe en cas de succès, et sa branche `else` a `err` :

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn main() {
    if age := check_age(30) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
    if age := check_age(-1) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 30
bad: age cannot be negative
```

## Propager

`!` après un appel renvoie l'erreur à votre appelant :

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age)!
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    println(enter(-1) or { 'denied' })
}
```
```output
welcome, 30
denied
```

`or { return err }` fait la même chose explicitement, et c'est l'idiome quand vous devez exécuter du code entre les deux :

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age) or { return err }
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    enter(-1) or { println('top: ${err.msg()}') }
}
```
```output
welcome, 30
top: age cannot be negative
```

## Pour aller plus loin

**Un résultat peut ne porter aucune valeur.** `!` seul signifie « peut échouer, rien en cas de succès » - la forme d'une validation ou d'une écriture :

```v
fn check(ok bool) ! {
    if !ok {
        return error('check failed')
    }
}

fn main() {
    check(true) or { println('unreachable') }
    check(false) or { println('caught ${err.msg()}') }
}
```
```output
caught check failed
```

**Un résultat peut porter plusieurs valeurs.** `!(int, int)` est une paire ou une erreur, et `or` fournit une paire :

```v
fn pair(s string) !(int, int) {
    parts := s.split('-')
    if parts.len != 2 {
        return error('need two parts')
    }
    return parts[0].int(), parts[1].int()
}

fn main() {
    a, b := pair('3-4') or { 0, 0 }
    println('${a} ${b}')
    c, d := pair('bad') or { -1, -1 }
    println('${c} ${d}')
}
```
```output
3 4
-1 -1
```

**`main` ne peut pas renvoyer un résultat.** `fn main() !` est une erreur de compilation : `main` ne peut pas renvoyer de valeurs. Gérez l'échec à l'intérieur de `main`.

**`?` et `!` ne sont pas interchangeables.** Utiliser `?` sur un appel résultat est déprécié - le compilateur dit « propagating a Result like an Option is deprecated, use `r(n)!` ». Utiliser `!` sur un appel option est une erreur de compilation (« to propagate a Result, the call must also return a Result type »).

**Les canaux peuvent signaler un échec à la fermeture.** `ch.close(error('...'))` stocke une erreur dans le canal ; une fois le tampon vidé, la lecture exécute le bloc `or` avec cette erreur dans `err` :

```v
fn main() {
    ch := chan int{cap: 1}
    ch <- 7
    ch.close(error('producer stopped'))
    println(<-ch or { -1 })
    x := <-ch or {
        println('err: ${err.msg()}')
        -2
    }
    println(x)
}
```
```output
7
err: producer stopped
-2
```

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `x := f()` quand `f` renvoie `!T` | Erreur de compilation : l'appel doit avoir un bloc `or` ou `!` | Ajoutez `or { ... }` ou `!` |
| Jeter un résultat comme instruction | Avertissement : il devrait avoir un bloc `or` ou `!` | Gérez-le |
| `r()?` sur un Result | Erreur de dépréciation | `r()!` |
| `o()!` sur une Option | Erreur de compilation : l'appel doit renvoyer un Result | `o()?` ou `or` |
| `fn main() !` | Erreur de compilation : `main` ne peut pas renvoyer de valeur | Gérez l'erreur dans `main` |
| Utiliser `err` hors de `or`/`else` | Nom indéfini | Déplacez le code dans le bloc |
| Un bloc `or` sans valeur pour un appel `!T` | Erreur de compilation : le bloc doit fournir un `T` | Renvoyez une valeur, ou `return`/`panic` |

## Référence

| Forme | Signification |
|---|---|
| `!T` | Un `T` ou un `IError` |
| `!` | Peut échouer, sans valeur de succès |
| `error('message')` | Une erreur de code 0 |
| `error_with_code('message', code)` | Une erreur avec un code |
| `x or { fallback }` | Déballe, ou utilise le repli |
| `x or { return err }` | Déballe, ou propage |
| `x or { panic(err) }` | Déballe, ou avorte |
| `x!` | Propage l'erreur (l'appelant renvoie `!T`) |
| `if x := f() { } else { }` | Déballe ; `err` est disponible dans `else` |
| `err.msg()`, `err.code()` | Le message et le code de l'erreur |
| `!(A, B)` | Un résultat à plusieurs valeurs |

## Exercices

1. Écrivez `safe_div(a int, b int) !int` qui renvoie `error('division by zero')` quand `b == 0`. Gérez-la une fois avec une valeur par défaut et une fois avec `return err`.
2. Écrivez une fonction `!(int, int)` et déstructurez-la dans un bloc `or`.
3. Ouvrez un canal, fermez-le avec `error('stopped')`, et affichez le message depuis le bloc `or` d'une réception.

## Suivant

[Erreurs personnalisées](ch09-03-custom-errors.md)
