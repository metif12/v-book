# Data Types

V is statically typed: every value has a type the compiler knows before the
program runs. Types decide what fits in a variable, what an operation means,
and which mistakes are caught at compile time instead of in production.

## Primitive types

| Type | Size (bytes) | Range or meaning |
|---|---|---|
| `i8` | 1 | -128 to 127 |
| `i16` | 2 | -32,768 to 32,767 |
| `i32` | 4 | -2^31 to 2^31-1 |
| `i64` | 8 | -2^63 to 2^63-1 |
| `int` | platform word | 8 bytes on 64-bit, 4 on 32-bit |
| `u8` | 1 | 0 to 255 |
| `u16` | 2 | 0 to 65,535 |
| `u32` | 4 | 0 to 2^32-1 |
| `u64` | 8 | 0 to 2^64-1 |
| `f32` | 4 | 32-bit floating point |
| `f64` | 8 | 64-bit floating point |
| `bool` | 1 | `true` or `false` |
| `rune` | 4 | one Unicode code point (`u32`) |
| `string` | header | UTF-8 text |

`i128` and `u128` also exist for 128-bit integers.

Older V code uses `byte`; it has been removed. Write `u8`.

`isize` and `usize` are the old names for `int` and `uint`; current V
deprecates them. Remember that `int` is the target's pointer width - use
`i64`/`i32` (or `u64`/`u32`) when the size must not depend on the target.

## Integers

```v
fn main() {
    small := i8(127)
    big := i64(9000000000)
    unsigned := u8(255)
    println('${small} ${big} ${unsigned}')
}
```
```output
127 9000000000 255
```

A literal alone is an `int`. Convert with `T(value)` when you need another
width:

```v
fn main() {
    n := 42
    wide := i64(n)
    narrow := u8(255)
    println('${n} ${wide} ${narrow}')
}
```
```output
42 42 255
```

## Integer arithmetic

`/` between integers throws the remainder away; `%` gives it back:

```v
fn main() {
    println(7 / 2)
    println(7 % 2)
}
```
```output
3
1
```

Overflow wraps silently - there is no panic:

```v
fn main() {
    x := i64(9223372036854775807)
    println(x + 1)
}
```
```output
-9223372036854775808
```

That is `i64`'s minimum. Check your ranges before doing arithmetic on values
that can grow.

## Floats

`f64` is the default floating type; `f32` halves the memory for less precision.

```v
fn main() {
    pi := 3.14159
    radius := 2.0
    println(pi * radius * radius)
    println(f64(1) / 3)
}
```
```output
12.56636
0.3333333333333333
```

Floating point is an approximation - never compare two floats with `==`.

## Booleans

```v
fn main() {
    ready := true
    println(!ready)
    println(ready && false)
    println(ready || false)
}
```
```output
false
false
true
```

`&&` and `||` short-circuit: the right side is not evaluated when the left
already decides the result.

## Strings

A `string` is a UTF-8 byte sequence. It is immutable, and it knows its own
length:

```v
fn main() {
    s := 'héllo'
    println(s.len)      // bytes, not characters
    println(s[0])       // 104: indexing gives a byte (u8)
    println(s.runes())  // the code points
}
```
```output
6
104
[`h`, `é`, `l`, `l`, `o`]
```

`é` is one character but two bytes, which is why `len` is 6 and `runes()` has
5 entries. Use `.runes()` when you care about characters.

Build strings with `+`, and append with `+=` when the variable is `mut`:

```v
fn main() {
    name := 'V'
    mut s := 'hello, ' + name
    s += '!'
    println(s)
    println('1 + 1 = ${1 + 1}')
}
```
```output
hello, V!
1 + 1 = 2
```

`${...}` interpolation works inside single-quoted strings and runs any
expression.

## Runes

A `rune` is one Unicode code point, written with backticks:

```v
fn main() {
    r := `A`
    println(r)
    println(int(r))
}
```
```output
A
65
```

## Conversion is always explicit

V never converts types behind your back:

```v ignore
fn main() {
    a := 1
    b := 2.0
    println(a + b) // does not compile: int and f64 do not mix
}
```

Write the conversion you mean:

```v
fn main() {
    println(int(3.9))   // 3: truncates
    println(f64(7) / 2) // 3.5
    println(u8(200))
}
```
```output
3
3.5
200
```

## Composite types

Primitive types are the leaves; the chapters ahead add the containers:
[arrays, maps and strings](ch08-collections.md), [structs](ch05-structs.md),
[enums and sum types](ch06-enums-and-sum-types.md).

```v
fn main() {
    numbers := [1, 2, 3]
    println(numbers)
}
```
```output
[1, 2, 3]
```

## 128-bit integers

`i128` and `u128` hold 128 bits, with the usual arithmetic, bitwise operators, shifts, comparisons and casts:

```v
fn main() {
	total := u128(1) << 100
	assert total / u128(4) == u128(1) << 98
	assert i128(-8) >> 1 == i128(-4) // an arithmetic shift keeps the sign
}
```

A shift by 128 or more gives `0`, overflow wraps, and division by zero panics like the other integer types. The compiler lowers each operation to a small helper: the C compiler's native `__int128` where it exists, and a portable two-limb implementation elsewhere (`-d v3_no_native_int128` forces the portable one). Literals can exceed 64 bits and keep their exact value, so `u128(31732946804115296442105984367)` is precise.

## Going deeper: sizes

`sizeof(T)` is a compile-time constant. It is useful when a type's size matters
for memory or when talking to C:

```v
fn main() {
    println(sizeof(int))
    println(sizeof(i64))
    println(sizeof(bool))
    println(sizeof(rune))
}
```
```output
8
8
1
4
```

`int` follows the platform word, so it is 8 here and 4 on a 32-bit build -
never assume 4. `bool` is one byte, and `rune` is 4 because it is a `u32`.

## Common mistakes

| Mistake | Why | Fix |
|---|---|---|
| Assuming `int` is 32-bit | It is the platform word | Use `i32` when you need exactly 4 bytes |
| Counting `'é'.len` as 1 | `len` counts bytes | Use `.runes()` for characters |
| `1 + 2.0` | No implicit conversion | `f64(1) + 2.0` |
| Comparing floats with `==` | Values are approximations | Compare with a tolerance |

## Exercises

1. Print the size of every integer type with `sizeof`.
2. Convert `2.99` to `int` and explain the result.
3. Print the byte length and the rune count of `'naïve'`.

## Next

[Functions](ch03-03-functions.md)
