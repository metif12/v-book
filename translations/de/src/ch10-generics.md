# Kapitel 10: Generics

Generics lassen Sie Code schreiben, der mit jedem Typ funktioniert. Ein Typparameter - das `T` in `[T]` - steht für einen konkreten Typ, den der Aufrufer wählt, sodass eine `Stack`-Definition `Stack[int]`, `Stack[string]` und jeden anderen Elementtyp bedient, ohne statische Typisierung aufzugeben.

V löst Generics zur Kompilierzeit auf. Für jeden Typ, den Sie verwenden, erzeugt der Compiler eine konkrete Version des Codes - die C-Ausgabe eines Programms, das `max[int]` und `max[f64]` aufruft, enthält zwei getrennte Funktionen, eine pro Typ.

## Die Grundlagen

Eine generische Funktion deklariert ihre Typparameter in eckigen Klammern:

```v
fn max[T](a T, b T) T {
    return if a > b { a } else { b }
}

fn main() {
    println(max(3, 7))
    println(max(3.14, 2.71))
    println(max('apple', 'pear'))
    println(max[int](3, 7))
}
```
```output
7
3.14
pear
7
```

`T` wird aus den Argumenten abgeleitet, `max(3, 7)` ist also `max[int]`. Sie können den Typ auch explizit nennen: `max[int](3, 7)`.

## Generische Structs

Ein Struct kann ebenfalls Typparameter tragen, und Methoden wiederholen sie:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) pop() ?T {
    if s.items.len == 0 {
        return none
    }
    return s.items.pop()
}

fn main() {
    mut s := Stack[int]{}
    s.push(1)
    s.push(2)
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
}
```
```output
2
1
-1
```

Der Elementtyp muss an der Konstruktionsstelle geschrieben werden: `Stack{}` kann `T` aus nichts ableiten.

Ein Struct kann mehrere Parameter haben, und eine Methode sieht alle:

```v
struct Pair[A, B] {
    first  A
    second B
}

fn (p Pair[A, B]) describe() string {
    return '${p.first} and ${p.second}'
}

fn main() {
    p := Pair[int, string]{first: 1, second: 'one'}
    println(p.describe())
}
```
```output
1 and one
```

## Was ein Typparameter kann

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

## Tiefer gehen

**Inferenz funktioniert aus Argumenten, nicht von der linken Seite.** `Stack{}` scheitert mit „could not infer generic type `T` in generic struct `Stack[T]`"; schreiben Sie `Stack[int]{}`.

**Generische Funktionen komponieren.** Eine Funktion kann eine andere Funktion entgegennehmen, und die Typparameter fließen durch:

```v
fn map_items[T, U](items []T, f fn (T) U) []U {
    mut out := []U{cap: items.len}
    for item in items {
        out << f(item)
    }
    return out
}

fn main() {
    println(map_items([1, 2, 3], fn (x int) string { return 'n${x}' }))
}
```
```output
['n1', 'n2', 'n3']
```

**Generische Map-Helfer brauchen zwei Parameter.** Der Schlüssel- und der Werttyp sind unabhängig:

```v
fn get_or[K, V](m map[K]V, key K, fallback V) V {
    return m[key] or { fallback }
}

fn main() {
    m := {
        'a': 1
        'b': 2
    }
    println(get_or(m, 'a', 0))
    println(get_or(m, 'z', 0))
}
```
```output
1
0
```

**Methoden können ihren eigenen Parameter hinzufügen.** Das `T` des Receivers und das `U` der Methode sind getrennt:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) map[U](f fn (T) U) []U {
    mut out := []U{}
    for item in s.items {
        out << f(item)
    }
    return out
}

fn main() {
    mut s := Stack[int]{}
    s.push(2)
    s.push(3)
    println(s.map(fn (x int) string { return x.str() }))
}
```
```output
['2', '3']
```

**Generische Structs können Options halten**, so drückt ein Container einen leeren Platz aus:

```v
struct Box[T] {
    value ?T
}

fn main() {
    b := Box[int]{}
    println(b.value or { -1 })
    c := Box[int]{value: 5}
    println(c.value or { -1 })
}
```
```output
-1
5
```

**Es gibt weitere generische Formen**: Interfaces (`interface Speaker[T]`), Sum-Type-Aliase (`type Value[T] = Foo | Bar`) und einfache Aliase (`type List[T] = []T`):

```v
type List[T] = []T

fn main() {
    x := List[int]([7, 8])
    println(x[0])
}
```
```output
7
```

**Reflexion über ein generisches Struct** ist zur Kompilierzeit verfügbar:

```v
struct User {
    name string
    age  int
}

fn fields[T](x T) {
    $for field in T.fields {
        println(field.name)
    }
}

fn main() {
    fields(User{name: 'V', age: 3})
}
```
```output
name
age
```

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `Stack{}` | Kompilierfehler: could not infer generic type `T` | `Stack[int]{}` |
| `fn f[T: int]` | Syntaxfehler: unexpected token `:` | V hat keine Constraints; verwenden Sie die Operationen, die Sie brauchen |
| `a > b` auf einem Struct `T` | Kompilierfehler bei der Instanziierung | Geben Sie dem Typ die Operation oder verwenden Sie einen anderen Typ |
| `x.hello()` auf einem `T` ohne `hello()` aufrufen | Kompilierfehler bei der Instanziierung | Übergeben Sie nur Typen, die es implementieren |
| Den Typ an einem Struct-Literal vergessen | Inferenzfehler | `Stack[int]{}` schreiben |

## Referenz

| Form | Bedeutung |
|---|---|
| `fn f[T](x T) T` | Eine generische Funktion |
| `f[int](x)` | Explizite Instanziierung |
| `struct S[T] { }` | Ein generisches Struct |
| `S[int]{}` | Es instanziieren |
| `fn (s S[T]) m() T` | Eine Methode auf einem generischen Struct |
| `fn (s S[T]) m[U](...)` | Eine Methode mit eigenem Parameter |
| `interface I[T] { }` | Ein generisches Interface |
| `type L[T] = []T` | Ein generischer Alias |
| `T(0)`, `sizeof(T)`, `T.name` | Operationen in generischem Code |
| `$if T is int { }` | Kompilierzeit-Typverzweigung |
| `$for field in T.fields { }` | Kompilierzeit-Feldreflexion |

## Übungen

1. Schreiben Sie `min[T]` und rufen Sie es mit `int`-, `f64`- und `string`-Werten auf.
2. Schreiben Sie eine generische `Queue[T]` mit `push` und `pop() ?T` und leeren Sie sie, bis sie `none` zurückgibt.
3. Schreiben Sie `contains[T](items []T, x T) bool` mit `==`. Mit welchen Typen lässt sie sich aufrufen, und warum?
