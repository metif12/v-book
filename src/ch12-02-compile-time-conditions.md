# Compile-time Conditions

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
## `$if` in generic code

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

## Reading `-d` values with `$d`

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

