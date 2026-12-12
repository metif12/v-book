# Access Modifiers

V hides everything by default. You open exactly what you mean to share, at two
levels: whole declarations, and individual struct fields.

## Declarations are private to their module

A function, struct, enum, constant or type is visible only inside its own
module unless it is marked `pub`:

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

A public function may return a private type: the caller can use the value and
its public fields without naming the type. See
[Module System](ch07-01-module-system.md) for how modules are laid out.

## Struct fields: five options

Struct fields are private and immutable by default. `pub` and `mut` change
that, as a section header or inline before a single field:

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

Inline modifiers keep declaration order:

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

An inline modifier applies only to that field (or comma-separated group); the
following fields return to the section's rules.

## What each combination allows

| Field modifier | Same module | Other module |
|---|---|---|
| (none) | read | no access |
| `mut` | read + write | no access |
| `pub` | read | read |
| `pub mut` | read + write | read + write |
| `__global` | read + write | read + write |

A field is only writable if it is `mut` or `pub mut` (or `__global`):
declaring the *variable* `mut` is not enough. `pub` alone is read-only
everywhere, even inside its own module.

`__global` is deliberately ugly - it is a global-ish escape hatch and is not
recommended.

## A worked example

Everything below is one module, so every field is reachable:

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

From another module the same struct reads differently:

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

## Methods have visibility too

A method is `pub` like any function:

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

## Going deeper

- Visibility is checked per module, not per file: two files in the same module share access.
- `pub` on the struct is separate from `pub` on its fields - a public struct can still have private fields.
- Private fields are still initializable from inside the module with a struct literal; outside, the literal cannot name them.
- Recent V also allows inline field modifiers (`pub mut d int`), which vfmt preserves.

## Common mistakes

| Mistake | Why | Fix |
|---|---|---|
| `u.name` from another module | Private fields are module-only | Add a public method |
| Struct is `pub`, fields are not | Fields have their own visibility | Mark the fields too |
| Expecting `mut` to export a field | `mut` is module-private | Use `pub mut` |
| Writing a `pub` field | `pub` is read-only everywhere | Use `pub mut` |

## Exercises

1. Define a `BankAccount` whose balance is private, with `pub` methods `balance()` and `deposit()`.
2. Explain what `pub` on a struct does and does not expose.
3. Why is `__global` spelled that way?

## Next

[Chapter 6: Enums and Sum Types](ch06-enums-and-sum-types.md)
