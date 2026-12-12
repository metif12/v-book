# Visibility

A module is a boundary, and visibility decides what crosses it. V hides
everything by default: a declaration is usable only inside its own module until
you mark it `pub`. That default is deliberate - a module's surface stays small
unless its author opens it - and the compiler enforces it at every use site.

## The basics

Start with a small library module and a program that imports it:

```v ignore
// lib/lib.v
module lib

pub const version = '1.0'

pub fn answer() int {
    return helper()
}

fn helper() int {
    return 42
}
```

```v ignore
// main.v
import lib

fn main() {
    println(lib.answer())   // OK: answer is pub
    println(lib.version)    // OK: version is pub
    // println(lib.helper()) // error: function `lib.helper` is private
}
```

`helper` still runs - `answer` calls it inside the module - but code outside
`lib` cannot name it.

### Types have visibility too

```v ignore
// lib/lib.v
module lib

pub struct User {
pub:
    name string
}

struct Session {
    token string
}

pub enum Role {
    admin
    guest
}

enum Secret {
    one
}
```

From `main`, `lib.User` and `lib.Role` are usable; `lib.Session` and
`lib.Secret` are not:

```v ignore
import lib

fn main() {
    u := lib.User{name: 'Ada'}
    println(u.name)
    println(lib.Role.admin)
    // s := lib.Session{}  // error: struct `lib.Session` was declared as private
    // println(lib.Secret.one) // error: enum `lib.Secret` is private
}
```

### Methods

A method is a function with a receiver, so it takes `pub` like any other:

```v ignore
module lib

pub struct Counter {
mut:
    n int
}

pub fn (mut c Counter) inc() {
    c.n++
}

fn (c Counter) reset() {
    // private: only lib can call this
}
```

From another module, `inc` is callable and `reset` is not
(`method 'lib.Counter.reset' is private`).

### Fields

Struct fields have their own visibility, independent of the struct's. The
modifiers are section headers or inline prefixes:

```v
struct Account {
mut:
    balance int
pub:
    owner string
pub mut:
    note string
}

fn main() {
    mut a := Account{
        balance: 10
        owner:   'Ada'
        note:    'first'
    }
    a.balance += 5
    a.note = 'second'
    println('${a.owner} ${a.balance} ${a.note}')
}
```
```output
Ada 15 second
```

Inside the owning module every field is reachable. From another module the
same struct reads very differently:

| Field modifier | Same module | Other module |
|---|---|---|
| (none) | read + write | no access |
| `mut` | read + write | no access |
| `pub` | read + write | read |
| `pub mut` | read + write | read + write |

Two rows surprise people:

- `pub` is public but **read-only** outside the module. Assigning to it fails
  with `field 'b' of struct 'lib.Mixed' is immutable`.
- `pub mut` is public **and writable** outside the module. It is not "mutable
  only in the parent module".

Struct literals follow the same rules. From another module you may set `pub`
and `pub mut` fields, but naming a private field fails with
`cannot access private field 'a' on 'lib.Mixed'`.

## Going deeper

- **Visibility is per module, not per file.** Two files in `lib/` share
  access. A private function in `lib.v` is callable from `other.v` in the same
  directory.
- **`v doc` is the API view.** `v doc lib` prints only the exported
  declarations: public constants, functions, types, fields and methods. If
  something is missing from that output, other modules cannot use it.
- **Errors name the module path.** The messages include the full path, such as
  `function 'modC.lib.priv_fn' is private`, which is precise but verbose.
- **`pub` on the type is separate from `pub` on its fields.** A public struct
  with private fields is normal: callers can hold and pass it, but only your
  module can read or write the hidden state.
- **Type aliases are transparent.** In 0.5.3 an unexported `type Alias = string`
  still resolves from another module, because the alias is replaced by its
  underlying type. Mark it `pub` anyway: `v doc` omits a private alias, so it
  is not part of the documented API.
- **Prefer methods to `pub mut` fields.** A public mutable field lets any
  importer break your invariants. A private field plus `pub fn` methods keeps
  the checks in one place.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Calling a private function from another module | `function 'lib.priv_fn' is private` | Mark it `pub`, or expose a public wrapper |
| Reading a private constant | `constant 'lib.priv_c' is private` | Add `pub` |
| Using a private struct | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | Declare it `pub struct` |
| Reading a private field | `field 'lib.Mixed.a' is not public` | Mark the field `pub` |
| Writing a `pub` field | `field 'b' of struct 'lib.Mixed' is immutable` | Use `pub mut` or a setter method |
| Expecting `mut` to export a field | Other modules still cannot see it | Use `pub mut` |
| Naming a private field in a literal | `cannot access private field 'a' on 'lib.Mixed'` | Use a constructor function |
| Calling a private method | `method 'lib.PubStruct.priv_method' is private` | Add `pub` to the method |

## Reference

| Declaration | Visible outside the module? |
|---|---|
| `fn f()` | No |
| `pub fn f()` | Yes |
| `const c = 1` | No |
| `pub const c = 1` | Yes |
| `struct S {}` | No |
| `pub struct S {}` | Yes |
| `enum E {}` / `pub enum E {}` | No / Yes |
| `type A = int` / `pub type A = int` | Alias resolves either way; `pub` documents it |
| `fn (s S) m()` | No |
| `pub fn (s S) m()` | Yes |

## Exercises

1. Build a `bank` module with a private `balance` field and public
   `balance()` and `deposit()` methods. Try to change the balance from `main`
   and read the error.
2. Add a `pub` field and a `pub mut` field to the same struct. From another
   module, discover which one you can assign and which one you cannot.
3. Run `v doc` on your module and compare its output with the source. Which
   declarations disappeared?

## Next

[VPM](ch07-03-vpm.md)
