# অতিরিক্ত C: V সিনট্যাক্স রেফারেন্স

V সিনট্যাক্সের এক-পৃষ্ঠার মানচিত্র। প্রতিটি রূপ কপি করার মতো একটি টুকরো - অধ্যায়গুলো বলে কখন কোনটি ব্যবহার করবেন।

## Module আর প্রোগ্রাম

```v ignore
module my_module            // the file's module; must match its directory

import os                   // a whole module
import net.http             // a submodule
import os as system         // under an alias
import os { input, getwd }   // selected symbols
```

প্রতিটি এক্সিকিউটেবলের ঠিক একটি এন্ট্রি পয়েন্ট থাকে:

```v
fn main() {
    println('Hello')
}
```
```output
Hello
```

## ফাংশন আর মেথড

```v ignore
fn add(a int, b int) int {
	return a + b
}

fn no_return(x string) {
	println(x)
}

fn change(mut x []int) { ... }        // mutable argument
fn read(x &Big) { ... }               // reference argument
fn change_ptr(mut x &Big) { ... }     // mutable reference argument

fn (p Point) label() string { ... }        // method
fn (mut p Point) move(dx int) { ... }      // mutable receiver
fn (p &Big) size() int { ... }             // reference receiver
```

একাধিক রিটার্ন মান:

```v ignore
fn divmod(a int, b int) (int, int) {
	return a / b, a % b
}
```

## টাইপ

```v ignore
type Callback = fn (int) int        // function type
type Id = int                      // alias
type Shape = Circle | Square       // sum type

struct Point {
	x int                          // private, immutable
mut:
	y int                          // private, mutable
pub:
	label string                   // public, read only
pub mut:
	color string                   // public, mutable inside the module
}

enum Color {
	red
	green
}

interface Named {
	name() string
}
```

বিল্টইন টাইপের নাম: `bool`, `string`, `rune`, `i8`/`i16`/`i32`/`i64`/`int`,
`u8`/`u16`/`u32`/`u64`, `f32`/`f64`, `i128`/`u128`, `[]T` (অ্যারে), `[N]T`
(নির্দিষ্ট অ্যারে), `map[K]V`, `?T` (option), `!T` (result), `chan T`, `&T`
(রেফারেন্স)।

## ভেরিয়েবল আর কনস্ট্যান্ট

```v ignore
x := 42              // declare, type inferred
mut y := 0           // mutable
y = 1                // assign
mut a, mut b := 1, 2 // several at once
_, z := two_values() // discard one
const answer = 42    // compile-time constant
```

## লিটারাল

```v ignore
numbers := [1, 2, 3]                 // array
empty := []int{}                    // typed empty array
fixed := [3]int{}                   // fixed-size array
grid := {
	'a': 1
	'b': 2
}                                   // map
name := 'V'                         // string
template := 'hello ${name}'         // interpolation
letter := `A`                       // rune
cstr := c'hello'                    // C string

p := Point{x: 1, y: 2}               // struct literal
short := Point{1, 2}                // all fields in order
updated := Point{...p, x: 10}        // update syntax
```

## কন্ট্রোল ফ্লো

```v ignore
if x > 0 {
	...
} else if x == 0 {
	...
} else {
	...
}

value := if x > 0 { 'pos' } else { 'non-pos' }   // if as an expression

for i in 0 .. 10 { ... }             // range, end excluded
for item in items { ... }            // array values
for i, item in items { ... }         // index, value
for key, val in m { ... }            // map entries
for i := 0; i < 10; i++ { ... }      // C style
for { ... break }                   // forever

match value {
	1 { 'one' }
	2, 3 { 'two or three' }
	else { 'other' }
}

defer { println('runs when the function returns') }
```

## Option, result আর এরর

```v ignore
fn find() ?int { return none }
fn load() !string { return error('failed') }

x := find() or { 0 }                 // default on none
y := load() or { return error('no: ${err}') }  // on error
```

## টাইপের উপর match

```v ignore
type Shape = Circle | Square

match shape {
	Circle { println(shape.radius) }  // smart cast
	Square { println(shape.side) }
}
```

## Attribute

```v ignore
@[inline]
fn small() { ... }

@[unsafe]
fn raw() { ... }

@[export: 'my_function']
fn exported() { ... }

@[if debug ?]
fn only_in_debug_builds() { ... }
```

Attribute ঘোষণার ঠিক উপরে বসে। সাম্প্রতিক V কয়েকটি যোগ করেছে, যার মধ্যে struct ফিল্ডের `@[soa]` আর টেস্টের `@[assert_continues]`।

## কম্পাইল-টাইম (`$`)

```v ignore
$if windows {
	// only compiled on Windows
} $else {
	// everything else
}

$for field in T.fields {
	println(field.name)
}

$d my_flag ? {
	// only when -d my_flag was passed
}
```

## কমেন্ট

```v ignore
// a line comment
/*
a block comment
   /* it can be nested */
*/
```

## সব একসাথে

```v
module main

struct Point {
mut:
	x int
	y int
}

fn (p Point) str() string {
	return '(${p.x}, ${p.y})'
}

fn main() {
	p := Point{x: 1, y: 2}
	println(p)
}
```
```output
(1, 2)
```

## পরবর্তী

[অতিরিক্ত D: স্ট্যান্ডার্ড লাইব্রেরি ওভারভিউ](appendix-d-stdlib-overview.md)
