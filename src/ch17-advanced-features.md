# Chapter 17: Advanced Features

Most of V is ordinary code: values, functions, control flow. This chapter is
about the layer above that - the parts of the language that run while the
program is still being compiled. Attributes tell the compiler something about a
declaration, `$if` and `$for` decide what the program will contain, and operator
overloading and compile-time reflection let a type describe itself. Used well,
they remove duplication and cost nothing at run time.

## The basics

### Attributes

An attribute is a compiler instruction written in `@[...]` directly before a
declaration. It applies to that declaration only, and several can be combined
with `;`.

`@[deprecated]` marks an item as old. The compiler warns wherever it is still
used, and an argument adds the reason:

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

The warnings are compile-time messages on stderr - the program still runs.

`@[inline]` asks the C compiler to paste a small function into its call sites,
removing the call overhead at the cost of a larger binary:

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

`@[unsafe]` marks a function as one that does dangerous things. Callers are
warned unless they call it inside an `unsafe` block:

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

### Compile-time conditions: `$if`

`$if` is an `if` that the compiler evaluates and removes. The branch that is
false is not compiled at all, so it may even contain code that only exists on
another platform.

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

`debug` is the flag `v -g` sets. `custom ?` is a flag of your own: the `?` means
"was `-d custom` passed?", so `v -d custom run main.v` flips that branch. The
same form works for the built-in flags - `$if windows`, `$if x64`,
`$if prealloc`, `$if ownership` - and the full list is in the reference section.

### Compile-time loops: `$for`

`$for` unrolls its body once per item of a source the compiler knows. Two
everyday sources are the segments of a compile-time string and the values of an
enum:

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

Each iteration is generated code: `segment` is a string literal in its own
scope, and the `$if` is decided separately for each one.

## Going deeper

### `$if` in generic code

Inside a generic function the type parameter `T` is known at compile time, so
`$if T is ...` lets one function have a different body per type - no interface,
no run-time type check:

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

### Reading `-d` values with `$d`

A `-d` flag can carry a value, and `$d('name', default)` reads it at compile
time. The type follows the default:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` prints `level = 3`; without the flag the default is
used.

### Attributes that depend on the build

`@[if condition]` compiles a declaration only when the condition holds, which is
how a debug-only helper exists in debug builds and vanishes in release builds:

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

Only functions that return nothing can carry `@[if]`, because a caller cannot
use a value that may not exist.

### Compile-time reflection

Every struct carries metadata the compiler can read: the names and types of its
fields, and the attributes written on them. `$for field in T.fields` walks that
metadata, and `$if field.typ is ...` narrows it.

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

`u.$(field.name)` is field access by a compile-time name. It only works outside
string interpolation - assign it to a local first.

The same machinery writes validation code once for every field:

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

The loop disappears at compile time: the finished program contains the checks
unrolled for the three fields, and nothing that looks at metadata at run time.

Sum types expose their variants the same way:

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

Methods can be reflected too. `$method()` calls the method the loop is
currently looking at:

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

### Operator overloading

V is deliberately conservative about operator overloading, but it allows it for
a short list of operators on user-defined types. An operator is a method whose
name is the operator:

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

Defining `+` also generates `+=`, and defining `==` and `<` generates `!=`,
`>`, `<=` and `>=` - which is why those four cannot be written yourself:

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

Indexing is overloaded with `[]`, and assignment through an index with `[]=`:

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

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `@[if debug]` on a function that returns a value | Compile error: only functions that do NOT return values can have `@[if debug]` tags | Return through a parameter, or move `$if` into the body |
| `$for x in some_array` | The body silently never runs - `$for` is not a run-time loop | Use a normal `for` for arrays |
| `println('${u.$(field.name)}')` | Parse error: unexpected token `${`, expecting name | Read it into a local: `value := u.$(field.name)` |
| Defining `>` or `!=` | Compile error: they are auto generated from `==` and `<` | Define `==` and `<` instead |
| Calling an `@[unsafe]` function outside `unsafe` | Warning: must be called from an `unsafe` block | Wrap the call in `unsafe { }` |
| `$if sizeof(int) == 1` | Compile error: cannot evaluate the condition at compile time | Use a run-time `if`, or `$compile_error` inside a supported `$if` |

## Reference

### Attributes

| Attribute | Effect |
|---|---|
| `@[deprecated]` | Warn where the declaration is used |
| `@[deprecated: 'reason']` | Same, with the reason in the warning |
| `@[inline]` / `@[noinline]` | Ask the C compiler to inline (or not inline) a function |
| `@[unsafe]` | Mark a function unsafe; callers are warned outside `unsafe` |
| `@[if flag]` | Compile the declaration only when `flag` holds; functions must return nothing |
| `@[direct_array_access]` | Trust the programmer's array indexes in the function, skipping bounds checks |
| `@[heap]` | Always allocate the struct on the heap (see [Chapter 18](ch18-memory-management.md)) |
| `@[packed]` | Pack struct fields without padding (see [Chapter 18](ch18-memory-management.md)) |

### Compile-time forms

| Form | Meaning |
|---|---|
| `$if cond { } $else { }` | Compile only the matching branch |
| `$if flag ? { }` | Branch on a `-d flag` |
| `$if cond { a } $else { b }` | The same, as an expression |
| `$for field in T.fields` | Unroll over struct fields |
| `$for e in T.values` | Unroll over enum values |
| `$for v in T.variants` | Unroll over sum type variants |
| `$for m in T.methods` | Unroll over methods |
| `$for a in T.attributes` | Unroll over declaration attributes |
| `$for part in 'a/b'.split('/')` | Unroll over a compile-time string split |
| `$d('name', default)` | Read the value of `-d name=value` |
| `$(field.name)` | Access a field by its reflected name |
| `$method(args)` | Call a method by its reflected name |
| `$embed_file(path)` | Embed a file in the executable at compile time |
| `$compile_error('msg')` / `$compile_warn('msg')` | Stop / warn the compilation |

### `$if` conditions

| Condition | True when |
|---|---|
| `windows`, `linux`, `macos` | Building for that OS |
| `x64` | Building for a 64-bit target |
| `debug` | Built with `-g` |
| `test` | Built by `v test` |
| `prealloc` | Built with `-prealloc` |
| `autofree` | Built with `-autofree` |
| `ownership` | Built with `-ownership` |
| `gcboehm` | Using the Boehm collector |
| `vgc` | Using V's own collector |
| `myflag ?` | Built with `-d myflag` |

### Operators you can overload

| Operator | Method form | Notes |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | Compound assignment is generated |
| `< ==` | `fn (a T) < (b T) bool` | Generate `> <= >=` and `!=` |
| `[]` | `fn (a T) [] (i int) E` | Index read |
| `[]=` | `fn (mut a T) []= (i int, v E)` | Index write |

## Exercises

1. Write a `@[deprecated: 'use area2']` wrapper around a function, call it, and read the warning.
2. Write `fn sum[T](values []T) T` that only compiles for numeric `T` using `$if T is int { ... } $else $if T is f64 { ... }`.
3. Add a `validate` method that uses `$for field in Config.fields` to reject empty strings, and a `@[json: 'name']` attribute on one field that the loop prints.

## Next

[Chapter 18: Memory Management](ch18-memory-management.md)
