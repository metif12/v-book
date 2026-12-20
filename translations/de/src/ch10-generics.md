# Kapitel 10: Generics

Generics lassen Sie Code schreiben, der mit jedem Typ funktioniert. Ein Typparameter - das `T` in `[T]` - steht für einen konkreten Typ, den der Aufrufer wählt, sodass eine `Stack`-Definition `Stack[int]`, `Stack[string]` und jeden anderen Elementtyp bedient, ohne statische Typisierung aufzugeben.

V löst Generics zur Kompilierzeit auf. Für jeden Typ, den Sie verwenden, erzeugt der Compiler eine konkrete Version des Codes - die C-Ausgabe eines Programms, das `max[int]` und `max[f64]` aufruft, enthält zwei getrennte Funktionen, eine pro Typ.

## In diesem Kapitel

- [Generische Funktionen](ch10-01-generic-functions.md)
- [Generische Structs](ch10-02-generic-structs.md)
- [Typparameter](ch10-03-type-parameters.md)
- [Generics und Comptime](ch10-04-by-example-generics-and-comptime.md)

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
