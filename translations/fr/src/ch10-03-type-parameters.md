# Paramètres de type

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
