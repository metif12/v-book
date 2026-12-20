# Variables and Types

`:=` declares, `mut` allows a change, and the type is inferred. The prose is in
[Variables and Mutability](ch03-01-variables.md) and [Data Types](ch03-02-data-types.md).

## Declaring and mutating

```v
fn main() {
	language := 'V'
	mut year := 2019
	year = 2026
	println('${language} ${year}')
}
```
```output
V 2026
```

Assigning to a variable that was not declared `mut` is a compile error, not a
runtime one.

## Types are inferred, and can be asked for

```v
fn main() {
	n := 42
	pi := 3.14
	ok := true
	letter := `V`
	println(typeof(n))
	println(typeof(pi))
	println(typeof(ok))
	println(typeof(letter))
}
```
```output
int
f64
bool
rune
```

## Conversions are explicit

```v
fn main() {
	n := 42
	wide := i64(n)
	small := u8(n)
	as_float := f64(n)
	println(wide)
	println(small)
	println(as_float)
}
```
```output
42
42
42.0
```

## Constants

```v
const max_retries = 3

fn main() {
	println(max_retries)
}
```
```output
3
```

## Fixed-width integers

```v
fn main() {
	a := i8(127)
	b := u16(65535)
	c := i64(9_000_000_000)
	println('${a} ${b} ${c}')
}
```
```output
127 65535 9000000000
```

## Next

[Flow of Control](ch03-07-by-example-flow-of-control.md).
