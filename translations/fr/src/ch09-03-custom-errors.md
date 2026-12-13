# Erreurs personnalisées

Le type d'erreur de V est l'interface `IError` : tout ce qui a `msg() string` et `code() int` est une erreur. Une bibliothèque peut renvoyer une erreur structurée qui porte des données au lieu d'une phrase, et l'appelant peut décider ce que signifie un échec précis sans faire correspondre le message.

## Les bases

Tout type qui implémente les deux méthodes est une erreur :

```v
struct ValidationError {
    field   string
    message string
}

fn (e ValidationError) msg() string {
    return 'invalid ${e.field}: ${e.message}'
}

fn (e ValidationError) code() int {
    return 100
}

fn validate_age(age int) ! {
    if age < 0 {
        return ValidationError{
            field:   'age'
            message: 'must not be negative'
        }
    }
}

fn main() {
    validate_age(-1) or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
100: invalid age: must not be negative
```

Une fonction qui peut échouer renvoie un résultat : `!` pour un résultat sans valeur de succès, ou `!T` pour un résultat qui en porte une.

## Lire les données de l'erreur

Une erreur personnalisée est une valeur de struct normale renvoyée par une fonction `!`. Comme c'est une struct, l'appelant peut lire ses champs après une vérification de type :

```v
struct RangeError {
    value int
    max   int
}

fn (e RangeError) msg() string {
    return '${e.value} is above ${e.max}'
}

fn (e RangeError) code() int {
    return 422
}

fn check(n int) !int {
    if n > 10 {
        return RangeError{
            value: n
            max:   10
        }
    }
    return n
}

fn main() {
    check(12) or {
        if err is RangeError {
            println('bad value: ${err.value}, max ${err.max}')
        }
    }
}
```
```output
bad value: 12, max 10
```

`err is RangeError` vérifie le type dynamique et déballe `err` vers ce type dans la branche.

## Faire correspondre un type d'erreur

`match` est la version multi-voies de `is` :

```v
struct NotFoundError {
    key string
}

fn (e NotFoundError) msg() string {
    return 'missing ${e.key}'
}

fn (e NotFoundError) code() int {
    return 300
}

struct LockedError {
    until i64
}

fn (e LockedError) msg() string {
    return 'locked until ${e.until}'
}

fn (e LockedError) code() int {
    return 301
}

fn lookup(k string) !string {
    if k == 'locked' {
        return LockedError{until: 5}
    }
    return NotFoundError{
        key: k
    }
}

fn main() {
    lookup('cache') or {
        match err {
            NotFoundError {
                println('missing ${err.key}')
            }
            LockedError {
                println('locked until ${err.until}')
            }
            else {
                println(err.msg())
            }
        }
    }
}
```
```output
missing cache
```

Contrairement à un `match` sur un type somme, le compilateur ne connaît pas tous les types d'erreur qu'une fonction peut renvoyer - `err` est une interface `IError`. Un `match` sans `else` ne fait silencieusement rien pour une erreur non appariée, donc écrivez toujours le `else` :

```v
struct AError {
    x int
}

fn (e AError) msg() string {
    return 'A'
}

fn (e AError) code() int {
    return 1
}

struct BError {
    y string
}

fn (e BError) msg() string {
    return 'B'
}

fn (e BError) code() int {
    return 2
}

fn make(n int) !int {
    if n == 0 {
        return AError{x: 1}
    }
    return BError{y: 'b'}
}

fn main() {
    make(1) or {
        match err {
            AError {
                println('A ${err.x}')
            }
        }
        println('after match')
    }
}
```
```output
after match
```

Seul `after match` est affiché : le `BError` n'a apparié aucune branche et aucune erreur n'a été signalée.

## Propager une erreur personnalisée

`or { return err }` transmet l'erreur inchangée, type compris :

```v
struct MenuError {
    missing string
}

fn (e MenuError) msg() string {
    return 'no such dish: ${e.missing}'
}

fn (e MenuError) code() int {
    return 200
}

fn order(dish string) !string {
    if dish == 'pizza' {
        return 'one pizza'
    }
    return MenuError{
        missing: dish
    }
}

fn order_for_table(table string, dish string) !string {
    ordered := order(dish) or { return err }
    return 'table ${table}: ${ordered}'
}

fn main() {
    ok := order_for_table('4', 'pizza') or { 'failed' }
    bad := order_for_table('4', 'soup') or { err.msg() }
    println('${ok} / ${bad}')
}
```
```output
table 4: one pizza / no such dish: soup
```

## Pour aller plus loin

**`code()` est obligatoire.** Une struct avec seulement `msg()` n'est pas une erreur. La transtyper en `IError` donne un message précis - « `M` doesn't implement method `code` of interface `IError` » - tandis que la renvoyer depuis une fonction `!T` dit seulement qu'elle ne peut pas servir de type résultat. Imbriquer la struct vide `Error` fournit un `code()` valant 0 :

```v
struct ParseError {
    Error
    text string
}

fn (e ParseError) msg() string {
    return 'cannot parse "${e.text}"'
}

fn parse(s string) !int {
    if s == '' {
        return ParseError{text: s}
    }
    return s.int()
}

fn main() {
    parse('') or {
        println('${err.msg()} code=${err.code()}')
    }
}
```
```output
cannot parse "" code=0
```

**`str()` n'est pas `msg()`.** `IError.str()` renvoie le message et ajoute le code quand il est positif :

```v
struct QuotaError {
    used int
}

fn (e QuotaError) msg() string {
    return 'quota exceeded'
}

fn (e QuotaError) code() int {
    return 429
}

fn upload() !int {
    return QuotaError{
        used: 10
    }
}

fn main() {
    upload() or {
        println('msg: ${err.msg()}')
        println('str: ${err.str()}')
    }
}
```
```output
msg: quota exceeded
str: quota exceeded; code: 429
```

**`error()` renvoie un `MessageError`, pas le `Error` vide.**
`error('plain')` a le code 0, et `err is Error` est faux pour lui :

```v
fn main() {
    e := error('plain')
    println(e.msg())
    println(e.code())
    println(e is Error)
}
```
```output
plain
0
false
```

**Une erreur peut porter un enum.** Le code peut être dérivé d'un champ, ce qui garde le code numérique et les données structurées synchronisés :

```v
enum Stage {
    parse
    validate
}

struct PipelineError {
    stage Stage
    text  string
}

fn (e PipelineError) msg() string {
    return '${e.stage}: ${e.text}'
}

fn (e PipelineError) code() int {
    return int(e.stage) + 1
}

fn run(s string) !int {
    if s == '' {
        return PipelineError{
            stage: .parse
            text:  'empty input'
        }
    }
    return 1
}

fn main() {
    run('') or {
        println('${err.code()}: ${err.msg()}')
        if err is PipelineError {
            println('stage=${err.stage}')
        }
    }
}
```
```output
1: parse: empty input
stage=parse
```

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Une struct avec seulement `msg()` | Erreur de compilation : elle n'implémente pas `code()` | Ajoutez `code()`, ou imbriquez `Error` |
| `match err` sans `else` | Les erreurs non appariées sont silencieusement ignorées | Ajoutez toujours `else` |
| Traiter `err` comme un type concret | C'est un `IError` | Utilisez `err is T` ou `match` |
| Aplatir des données dans `error('...')` | La structure est perdue | Renvoyez la struct |
| Croire que `str()` égale `msg()` | `str()` ajoute le code | Utilisez `msg()` |

## Référence

| Forme | Signification |
|---|---|
| `IError` | L'interface d'erreur : `msg() string`, `code() int` |
| `error('message')` | Un `MessageError` de code 0 |
| `error_with_code('message', code)` | Un `MessageError` avec un code |
| `err.msg()`, `err.code()`, `err.str()` | Le message, le code et la forme d'affichage de l'erreur |
| `err is T` | Test de type ; `err` est un `T` dans la branche |
| `match err { T { } else { } }` | Dispatch sur le type d'erreur |
| `struct E { Error }` | Hérite d'un `code()` par défaut |

## Exercices

1. Écrivez un `ConfigError` qui porte le chemin d'un fichier de config manquant, et renvoyez-le depuis une fonction `load_config(path string) !`.
2. Écrivez `fn safe_div(a int, b int) ?int` et deux sites d'appel : un qui propage, un qui substitue une valeur par défaut.
3. Transformez une fonction `!string` en `?string` et notez ce qui change à chaque site d'appel.
