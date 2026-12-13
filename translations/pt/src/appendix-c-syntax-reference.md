# Apêndice C: Referência de Sintaxe V

Um mapa de uma página da sintaxe de V. Cada forma é um fragmento para copiar - os capítulos explicam quando usá-la.

## Módulos e programas

```v ignore
module my_module            // the file's module; must match its directory

import os                   // a whole module
import net.http             // a submodule
import os as system         // under an alias
import os { input, getwd }   // selected symbols
```

Todo executável tem exatamente um ponto de entrada:

```v
fn main() {
    println('Hello')
}
```
```output
Hello
```

## Funções e métodos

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

Múltiplos valores de retorno:

```v ignore
fn divmod(a int, b int) (int, int) {
	return a / b, a % b
}
```

## Tipos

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

Nomes de tipos embutidos: `bool`, `string`, `rune`, `i8`/`i16`/`i32`/`i64`/`int`,
`u8`/`u16`/`u32`/`u64`, `f32`/`f64`, `i128`/`u128`, `[]T` (array), `[N]T`
(array fixo), `map[K]V`, `?T` (option), `!T` (result), `chan T`, `&T`
(referência).

## Variáveis e constantes

```v ignore
x := 42              // declare, type inferred
mut y := 0           // mutable
y = 1                // assign
mut a, mut b := 1, 2 // several at once
_, z := two_values() // discard one
const answer = 42    // compile-time constant
```

## Literais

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

## Fluxo de controle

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

## Options, results e erros

```v ignore
fn find() ?int { return none }
fn load() !string { return error('failed') }

x := find() or { 0 }                 // default on none
y := load() or { return error('no: ${err}') }  // on error
```

## Match em tipos

```v ignore
type Shape = Circle | Square

match shape {
	Circle { println(shape.radius) }  // smart cast
	Square { println(shape.side) }
}
```

## Atributos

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

Atributos ficam diretamente acima da declaração. V recente adicionou vários, incluindo `@[soa]` para campos de struct e `@[assert_continues]` para testes.

## Tempo de compilação (`$`)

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

## Comentários

```v ignore
// a line comment
/*
a block comment
   /* it can be nested */
*/
```

## Juntando tudo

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

## Próximo

[Apêndice D: Visão Geral da Biblioteca Padrão](appendix-d-stdlib-overview.md)
