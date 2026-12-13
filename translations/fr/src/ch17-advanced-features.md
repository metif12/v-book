# Chapitre 17 : Fonctionnalités avancées

La majeure partie de V est du code ordinaire : valeurs, fonctions, flux de contrôle. Ce chapitre porte sur la couche au-dessus - les parties du langage qui s'exécutent pendant que le programme est encore en cours de compilation. Les attributs disent quelque chose au compilateur sur une déclaration, `$if` et `$for` décident de ce que contiendra le programme, et la surcharge d'opérateurs et la réflexion à la compilation permettent à un type de se décrire lui-même. Bien utilisés, ils suppriment la duplication et ne coûtent rien à l'exécution.

## Les bases

### Attributs

Un attribut est une instruction au compilateur écrite en `@[...]` juste avant une déclaration. Il ne s'applique qu'à cette déclaration, et plusieurs peuvent être combinés avec `;`.

`@[deprecated]` marque un élément comme ancien. Le compilateur avertit partout où il est encore utilisé, et un argument ajoute la raison :

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

Les avertissements sont des messages de compilation sur stderr - le programme s'exécute quand même.

`@[inline]` demande au compilateur C de coller une petite fonction à ses sites d'appel, supprimant le coût de l'appel au prix d'un binaire plus gros :

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` marque une fonction comme faisant des choses dangereuses. Les appelants sont avertis sauf s'ils l'appellent dans un bloc `unsafe` :

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```

### Conditions à la compilation : `$if`

`$if` est un `if` que le compilateur évalue et retire. La branche fausse n'est pas compilée du tout, donc elle peut même contenir du code qui n'existe que sur une autre plateforme.

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug` est le drapeau posé par `v -g`. `custom ?` est un drapeau à vous : le `?` signifie « `-d custom` a-t-il été passé ? », donc `v -d custom run main.v` bascule cette branche. La même forme fonctionne pour les drapeaux intégrés - `$if windows`, `$if x64`, `$if prealloc`, `$if ownership` - et la liste complète est dans la section de référence.

### Boucles à la compilation : `$for`

`$for` déroule son corps une fois par élément d'une source que le compilateur connaît. Deux sources du quotidien sont les segments d'une chaîne à la compilation et les valeurs d'un enum :

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

Chaque itération est du code généré : `segment` est un littéral de chaîne dans sa propre portée, et le `$if` est décidé séparément pour chacun.

## Pour aller plus loin

### `$if` dans du code générique

Dans une fonction générique, le paramètre de type `T` est connu à la compilation, donc `$if T is ...` permet à une fonction d'avoir un corps différent par type - sans interface, sans vérification de type à l'exécution :

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

### Lire les valeurs de `-d` avec `$d`

Un drapeau `-d` peut porter une valeur, et `$d('name', default)` la lit à la compilation. Le type suit la valeur par défaut :

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` affiche `level = 3` ; sans le drapeau, la valeur par défaut est utilisée.

### Attributs qui dépendent de la compilation

`@[if condition]` ne compile une déclaration que quand la condition est vraie, ce qui permet à un auxiliaire réservé au debug d'exister en compilation debug et de disparaître en release :

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

Seules les fonctions qui ne renvoient rien peuvent porter `@[if]`, car un appelant ne peut pas utiliser une valeur qui n'existe peut-être pas.

### Réflexion à la compilation

Chaque struct porte des métadonnées que le compilateur peut lire : les noms et types de ses champs, et les attributs écrits dessus. `$for field in T.fields` parcourt ces métadonnées, et `$if field.typ is ...` les rétrécit.

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)` est l'accès à un champ par un nom connu à la compilation. Cela ne fonctionne qu'en dehors de l'interpolation de chaînes - affectez-le d'abord à une locale.

La même mécanique écrit une fois du code de validation pour chaque champ :

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

La boucle disparaît à la compilation : le programme fini contient les vérifications déroulées pour les trois champs, et rien qui regarde des métadonnées à l'exécution.

Les types somme exposent leurs variantes de la même façon :

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

Les méthodes peuvent aussi être reflétées. `$method()` appelle la méthode que la boucle regarde en ce moment :

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

### Surcharge d'opérateurs

V est délibérément prudent sur la surcharge d'opérateurs, mais elle l'autorise pour une courte liste d'opérateurs sur des types définis par l'utilisateur. Un opérateur est une méthode dont le nom est l'opérateur :

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

Définir `+` génère aussi `+=`, et définir `==` et `<` génère `!=`, `>`, `<=` et `>=` - c'est pourquoi ces quatre-là ne peuvent pas être écrits vous-même :

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

L'indexation se surcharge avec `[]`, et l'affectation par indice avec `[]=` :

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `@[if debug]` sur une fonction qui renvoie une valeur | Erreur de compilation : only functions that do NOT return values can have `@[if debug]` tags | Renvoyez via un paramètre, ou déplacez `$if` dans le corps |
| `$for x in some_array` | Le corps ne s'exécute jamais silencieusement - `$for` n'est pas une boucle d'exécution | Utilisez un `for` normal pour les tableaux |
| `println('${u.$(field.name)}')` | Erreur de syntaxe : unexpected token `${`, expecting name | Lisez-le dans une locale : `value := u.$(field.name)` |
| Définir `>` ou `!=` | Erreur de compilation : ils sont générés automatiquement depuis `==` et `<` | Définissez `==` et `<` à la place |
| Appeler une fonction `@[unsafe]` hors de `unsafe` | Avertissement : must be called from an `unsafe` block | Enveloppez l'appel dans `unsafe { }` |
| `$if sizeof(int) == 1` | Erreur de compilation : cannot evaluate the condition at compile time | Utilisez un `if` d'exécution, ou `$compile_error` dans un `$if` pris en charge |

## Référence

### Attributs

| Attribut | Effet |
|---|---|
| `@[deprecated]` | Avertit là où la déclaration est utilisée |
| `@[deprecated: 'reason']` | Idem, avec la raison dans l'avertissement |
| `@[inline]` / `@[noinline]` | Demande au compilateur C d'inliner (ou non) une fonction |
| `@[unsafe]` | Marque une fonction comme risquée ; les appelants sont avertis hors `unsafe` |
| `@[if flag]` | Ne compile la déclaration que quand `flag` est vrai ; les fonctions doivent ne rien renvoyer |
| `@[direct_array_access]` | Fait confiance aux indices de tableau du programmeur dans la fonction, en sautant les vérifications de bornes |
| `@[heap]` | Alloue toujours la struct sur le tas (voir [Chapitre 18](ch18-memory-management.md)) |
| `@[packed]` | Emballe les champs de struct sans remplissage (voir [Chapitre 18](ch18-memory-management.md)) |

### Formes à la compilation

| Forme | Signification |
|---|---|
| `$if cond { } $else { }` | Ne compile que la branche correspondante |
| `$if flag ? { }` | Branche sur un `-d flag` |
| `$if cond { a } $else { b }` | Idem, en expression |
| `$for field in T.fields` | Déroule sur les champs de struct |
| `$for e in T.values` | Déroule sur les valeurs d'enum |
| `$for v in T.variants` | Déroule sur les variantes de type somme |
| `$for m in T.methods` | Déroule sur les méthodes |
| `$for a in T.attributes` | Déroule sur les attributs de déclaration |
| `$for part in 'a/b'.split('/')` | Déroule sur un découpage de chaîne à la compilation |
| `$d('name', default)` | Lit la valeur de `-d name=value` |
| `$(field.name)` | Accède à un champ par son nom reflété |
| `$method(args)` | Appelle une méthode par son nom reflété |
| `$embed_file(path)` | Intègre un fichier dans l'exécutable à la compilation |
| `$compile_error('msg')` / `$compile_warn('msg')` | Arrête / avertit la compilation |

### Conditions `$if`

| Condition | Vraie quand |
|---|---|
| `windows`, `linux`, `macos` | Compilation pour cet OS |
| `x64` | Compilation pour une cible 64 bits |
| `debug` | Compilé avec `-g` |
| `test` | Compilé par `v test` |
| `prealloc` | Compilé avec `-prealloc` |
| `autofree` | Compilé avec `-autofree` |
| `ownership` | Compilé avec `-ownership` |
| `gcboehm` | Utilise le collecteur Boehm |
| `vgc` | Utilise le collecteur propre à V |
| `myflag ?` | Compilé avec `-d myflag` |

### Opérateurs surchargeables

| Opérateur | Forme de méthode | Notes |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | L'affectation composée est générée |
| `< ==` | `fn (a T) < (b T) bool` | Génèrent `> <= >=` et `!=` |
| `[]` | `fn (a T) [] (i int) E` | Lecture par indice |
| `[]=` | `fn (mut a T) []= (i int, v E)` | Écriture par indice |

## Exercices

1. Écrivez un wrapper `@[deprecated: 'use area2']` autour d'une fonction, appelez-le, et lisez l'avertissement.
2. Écrivez `fn sum[T](values []T) T` qui ne compile que pour un `T` numérique en utilisant `$if T is int { ... } $else $if T is f64 { ... }`.
3. Ajoutez une méthode `validate` qui utilise `$for field in Config.fields` pour rejeter les chaînes vides, et un attribut `@[json: 'name']` sur un champ que la boucle affiche.

## Suivant

[Chapitre 18 : Gestion mémoire](ch18-memory-management.md)
