# Variables and Mutability

In V, variables are immutable by default:

```v
fn main() {
    name := 'V'
    // name = 'Go'  // Error: name is immutable

    mut count := 0
    count = 1  // OK: count is mutable
    count++
    println(count)
}
```
```output
    1 | fn main() {
    2 |     name := 'V'
      |     ~~~~
    3 |     // name = 'Go'  // Error: name is immutable
2
```

## Declaration

Use `:=` to declare and initialize:

```v
x := 42
name := 'V'
is_ready := true
```
```output
    1 | x := 42
      | ^
    2 | name := 'V'
    3 | is_ready := true
    1 | x := 42
    2 | name := 'V'
      | ~~~~
    3 | is_ready := true
    1 | x := 42
    2 | name := 'V'
    3 | is_ready := true
      | ~~~~~~~~
```

## Type inference

V infers types from the initializer:

```v
a := 42      // int
b := 3.14    // f64
c := 'hello' // string
d := true    // bool
```
```output
    1 | a := 42      // int
      | ^
    2 | b := 3.14    // f64
    3 | c := 'hello' // string
    1 | a := 42      // int
    2 | b := 3.14    // f64
      | ^
    3 | c := 'hello' // string
    4 | d := true    // bool
    1 | a := 42      // int
    2 | b := 3.14    // f64
    3 | c := 'hello' // string
      | ^
    4 | d := true    // bool
    2 | b := 3.14    // f64
    3 | c := 'hello' // string
    4 | d := true    // bool
      | ^
```

## Explicit types

You can specify types explicitly:

```v
a := i64(42)
b := f32(3.14)
c := u8(255)
```
```output
    1 | a := i64(42)
      | ^
    2 | b := f32(3.14)
    3 | c := u8(255)
    1 | a := i64(42)
    2 | b := f32(3.14)
      | ^
    3 | c := u8(255)
    1 | a := i64(42)
    2 | b := f32(3.14)
    3 | c := u8(255)
      | ^
```

## Next

[Data Types](ch03-02-data-types.md)
