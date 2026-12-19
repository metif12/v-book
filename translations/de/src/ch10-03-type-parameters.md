# Type Parameters

V hat keine Constraint-Syntax: `fn sum[T: int]` ist ein Syntaxfehler. Stattdessen kann `T` alles, was die Typen unterstützen, mit denen Sie es instanziieren:

- Operatoren: `>` funktioniert für `int`, `f64` und `string`, `max[T]` funktioniert also für sie. Ein Struct ohne `>` scheitert bei der Instanziierung.
- Methoden: Eine generische Funktion darf eine Methode auf `T` aufrufen, wenn jeder Typ, mit dem sie aufgerufen wird, sie hat:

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

- Konvertierungen und Reflexion: `T(0)` konvertiert ein Literal (für numerische Typen), und `T.name` ist der Name des Typs zur Kompilierzeit:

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

- Kompilierzeit-Verzweigungen: `$if T is int` wird pro Instanziierung aufgelöst:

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
