# Appendix B: Operators

V has the operator set you expect from a C-family language, with a few rules of its own: operations do not convert types implicitly, and `&&`/`||` short-circuit.

## Arithmetic

```v
fn main() {
    println(1 + 2 * 3)
    println(7 / 2)
    println(7 % 2)
    println(2 ** 10)
}
```
```output
7
3
1
1024
```

| Operator | Meaning |
|---|---|
| `+` | Addition (also string concatenation) |
| `-` | Subtraction |
| `*` | Multiplication |
| `/` | Division - truncates for integers |
| `%` | Remainder (modulo) |
| `**` | Power (new in 0.5.x) |

Operands must share a type: `1 + 2.0` does not compile. Convert explicitly (`f64(1) + 2.0`).

## Strings

```v
fn main() {
    name := 'V'
    mut s := 'Hello, ' + name
    s += '!'
    println(s)
}
```
```output
Hello, V!
```

`+` concatenates strings; `+=` appends. There is no string repetition operator.

## Comparison

| Operator | Meaning |
|---|---|
| `==` | Equal |
| `!=` | Not equal |
| `<` | Less than |
| `>` | Greater than |
| `<=` | Less than or equal |
| `>=` | Greater than or equal |

Comparisons return `bool` and require comparable operands of the same type.

## Logical

```v
fn boom() bool {
    println('boom')
    return true
}

fn main() {
    println(1 < 2)
    println(1 == 2)
    println(false && boom())
    println(true || boom())
}
```
```output
true
false
false
true
```

| Operator | Meaning |
|---|---|
| `&&` | Logical AND |
| `\|\|` | Logical OR |
| `!` | Logical NOT |

`boom()` never runs: the left operand already decides the result. That is short-circuiting.

## Bitwise

```v
fn main() {
    println(10 & 6)
    println(10 | 6)
    println(10 ^ 6)
    println(~10)
    println(1 << 4)
    println(16 >> 2)
}
```
```output
2
14
12
-11
16
4
```

| Operator | Meaning |
|---|---|
| `&` | Bitwise AND |
| `\|` | Bitwise OR |
| `^` | Bitwise XOR |
| `~` | Bitwise NOT |
| `<<` | Left shift |
| `>>` | Right shift |

These work on integer types.

## Assignment

```v
fn main() {
    mut x := 10
    x += 5
    x -= 3
    x *= 2
    x /= 4
    x %= 4
    println(x)
    mut bits := 12
    bits &= 10
    bits |= 1
    bits ^= 15
    bits <<= 2
    bits >>= 1
    println(bits)
}
```
```output
2
12
```

| Operator | Meaning |
|---|---|
| `=` | Assign to an existing variable |
| `:=` | Declare and initialize |
| `+=` `-=` `*=` `/=` `%=` | Arithmetic and assign |
| `&=` `\|=` `^=` `<<=` `>>=` | Bitwise and assign |

## Increment and decrement

`++` and `--` are statements, not expressions:

```v
fn main() {
    mut i := 0
    i++
    i++
    i--
    println(i)
}
```
```output
1
```

## Membership and range

```v
fn main() {
    println(3 in [1, 2, 3])
    println('a' in {'a': 1})
    for i in 0 .. 3 {
        println(i)
    }
}
```
```output
true
true
0
1
2
```

| Operator | Meaning |
|---|---|
| `in` | Membership in an array or map |
| `is` | Type test (interfaces and sum types) |
| `..` | Range, upper bound excluded |

## Precedence in practice

When in doubt, add parentheses. These expressions show how V actually groups them - the printed values are the answer:

```v
fn main() {
    println(1 + 2 * 3)
    println(1 << 2 + 1)
    println(1 & 3 == 3)
    println(true || false && false)
}
```
```output
7
5
false
true
```

## Not operators

V has no ternary `? :` - use an `if` expression instead:

```v
fn main() {
    n := 5
    println(if n % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
odd
```

`&` (address) and `*` (dereference) are covered in [References](ch04-04-references.md).

## Next

[Appendix C: V Syntax Reference](appendix-c-syntax-reference.md)
