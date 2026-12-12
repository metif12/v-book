# Embedded Structs

Embedding puts one struct inside another without a field name. The inner
struct's fields and methods are promoted to the outer one, which is how V
expresses "has a" relationships without inheritance: a `Circle` has a `Point`
and a radius, and can use the point's fields directly.

## Embedding a value

Write the type name alone on a line inside the outer struct:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        Name: Name{
            first: 'Ada'
            last:  'Lovelace'
        }
        age:   36
    }
    // Promoted fields: they are read as if they were declared on Person.
    println('${p.first} ${p.last}, ${p.age}')
    println(p.Name.first)
}
```
```output
Ada Lovelace, 36
Ada
```

The embedded field keeps its type name, so `p.Name.first` is always available
as the explicit form. Promotion is what lets you write `p.first`.

## Initializing promoted fields

A literal may set the promoted names directly instead of building the inner
struct by hand:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        first: 'Ada'
        last:  'Lovelace'
        age:   36
    }
    println(p)
}
```
```output
Person{
    Name: Name{
        first: 'Ada'
        last: 'Lovelace'
    }
    age: 36
}
```

Both styles are valid; the explicit `Name: Name{...}` form is clearer when
several embedded structs share field names.

## Embedding for methods

The common reason to embed is method promotion. A small reusable type brings
its behaviour with it:

```v
struct Timestamp {
    created_at i64
}

fn (t Timestamp) age_seconds(now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(note.age_seconds(160))
    println(note.text)
}
```
```output
60
buy milk
```

`Note` has `text` of its own and `age_seconds` from `Timestamp`, without
declaring anything.

## Resolving a name clash

When two embedded types expose the same name, the reference is ambiguous and
the compiler refuses it:

```v ignore
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.value) // error: ambiguous field `value`
}
```

The fix is to be explicit at the point of use:

```v
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.Alpha.value)
    println(o.Beta.value)
}
```
```output
from Alpha
from Beta
```

A field declared on the outer struct itself wins over a single embedded field
with the same name:

```v
struct Base {
    value string = 'base'
}

struct Outer {
    Base
    value string = 'outer'
}

fn main() {
    o := Outer{}
    println(o.value)
    println(o.Base.value)
}
```
```output
outer
base
```

## Going deeper

### An outer method overrides a promoted one

If the outer type declares a method with the same name as an embedded type's
method, the outer one wins for direct calls. The embedded method stays
reachable through the field name:

```v
struct Base {
mut:
    n int
}

fn (mut b Base) bump() {
    b.n++
}

fn (b Base) describe() string {
    return 'Base(${b.n})'
}

struct Child {
    Base
    name string
}

fn (c Child) describe() string {
    return 'Child ${c.name} / ${c.Base.describe()}'
}

fn main() {
    mut c := Child{
        Base: Base{n: 1}
        name: 'x'
    }
    c.bump()
    println(c.n)
    println(c.describe())
    println(c.Base.describe())
}
```
```output
2
Child x / Base(2)
Base(2)
```

`c.bump()` is the promoted method, `c.describe()` is `Child`'s, and
`c.Base.describe()` is the embedded one.

### Across modules, exported members are promoted

Embedding a `pub` struct from another module promotes its `pub` fields and
`pub` methods, so the outer type can use them like its own:

```v ignore
// in module geo
pub struct Name {
pub:
    first string
}

pub fn (n Name) full() string {
    return n.first
}

// in main
import geo

struct Person {
    geo.Name
    age int
}

fn main() {
    p := Person{
        Name: geo.Name{first: 'Ada'}
        age:  36
    }
    println(p.first)    // promoted pub field
    println(p.full())   // promoted pub method
}
```

### Embedding is not inheritance

An embedded struct is a value inside a struct, not a base class. There is no
virtual dispatch: a method call on an embedded value runs that value's own
method. And a `Note` cannot be passed where a `Timestamp` is expected - pass
`note.Timestamp` instead:

```v
struct Timestamp {
    created_at i64
}

fn age(t Timestamp, now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(age(note.Timestamp, 160))
}
```
```output
60
```

If you need polymorphism - one function accepting several types - use an
interface or a sum type instead; see
[Chapter 6](ch06-enums-and-sum-types.md).

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `o.value` with two embedded `value` fields | `` ambiguous field `value` `` | Qualify: `o.Alpha.value` |
| Expecting promoted fields to be a subtype | A `Note` is not a `Timestamp` | Pass `note.Timestamp` |
| Forgetting to initialize the embedded struct | It gets its zero value | Set `Name: Name{...}` or the promoted fields |
| Assuming an outer method is overridden virtually | The outer method simply wins by name | Call `c.Base.describe()` for the inner one |

## Reference

| Form | Meaning |
|---|---|
| `struct Outer { Inner }` | Embed `Inner` as a value |
| `Outer{Inner: Inner{...}}` | Initialize the embedded value explicitly |
| `Outer{field: ...}` | Initialize promoted fields directly |
| `o.field` | Promoted field access |
| `o.Inner.field` | Explicit field access |
| `o.method()` | Promoted or overridden method call |
| `o.Inner.method()` | Call the embedded type's method explicitly |

## Exercises

1. Embed a `Rect` into a `Frame` and show a promoted method on the `Frame`.
2. Write two structs that both embed `Timestamp`, and call `age_seconds` on each.
3. Create a deliberate name clash and fix it by being explicit at the call site.

## Next

[Access Modifiers](ch05-04-access-modifiers.md)
