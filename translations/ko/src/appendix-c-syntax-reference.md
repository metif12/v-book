# 부록 C: V 문법 레퍼런스

V 문법의 한 페이지 지도입니다. 각 형태는 복사해 쓸 조각입니다 - 언제 쓰는지는 각 장이 설명합니다.

## 모듈과 프로그램

```v ignore
module my_module            // the file's module; must match its directory

import os                   // a whole module
import net.http             // a submodule
import os as system         // under an alias
import os { input, getwd }   // selected symbols
```

모든 실행 파일에는 진입점이 정확히 하나 있습니다:

```v
fn main() {
    println('Hello')
}
```
```output
Hello
```

## 함수와 메서드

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

여러 반환 값:

```v ignore
fn divmod(a int, b int) (int, int) {
	return a / b, a % b
}
```

## 타입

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

내장 타입 이름: `bool`, `string`, `rune`, `i8`/`i16`/`i32`/`i64`/`int`,
`u8`/`u16`/`u32`/`u64`, `f32`/`f64`, `i128`/`u128`, `[]T` (배열), `[N]T`
(고정 배열), `map[K]V`, `?T` (옵션), `!T` (결과), `chan T`, `&T`
(참조).

## 변수와 상수

```v ignore
x := 42              // declare, type inferred
mut y := 0           // mutable
y = 1                // assign
mut a, mut b := 1, 2 // several at once
_, z := two_values() // discard one
const answer = 42    // compile-time constant
```

## 리터럴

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

## 제어 흐름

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

## 옵션, 결과, 에러

```v ignore
fn find() ?int { return none }
fn load() !string { return error('failed') }

x := find() or { 0 }                 // default on none
y := load() or { return error('no: ${err}') }  // on error
```

## 타입에 대한 match

```v ignore
type Shape = Circle | Square

match shape {
	Circle { println(shape.radius) }  // smart cast
	Square { println(shape.side) }
}
```

## 어트리뷰트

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

어트리뷰트는 선언 바로 위에 놓입니다. 최근 V는 struct 필드를 위한 `@[soa]`, 테스트를 위한 `@[assert_continues]` 등 여러 개를 추가했습니다.

## 컴파일 시점 (`$`)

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

## 주석

```v ignore
// a line comment
/*
a block comment
   /* it can be nested */
*/
```

## 종합하기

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

## 다음

[부록 D: 표준 라이브러리 개요](appendix-d-stdlib-overview.md)
