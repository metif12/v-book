# Annexe C : Référence de syntaxe V

Une carte d'une page de la syntaxe de V. Chaque forme est un fragment à copier - les chapitres expliquent quand l'utiliser.

## Modules et programmes

```v ignore
module my_module            // the file's module; must match its directory

import os                   // a whole module
import net.http             // a submodule
import os as system         // under an alias
import os { input, getwd }   // selected symbols
```

Chaque exécutable a exactement un point d'entrée :

```v
fn main() {
    println('Hello')
}
```
```output
Hello
```

## Fonctions et méthodes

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

Plusieurs valeurs de retour :

```v ignore
fn divmod(a int, b int) (int, int) {
	return a / b, a % b
}
```

## Types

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

Noms de types intégrés : `bool`, `string`, `rune`, `i8`/`i16`/`i32`/`i64`/`int`, `u8`/`u16`/`u32`/`u64`, `f32`/`f64`, `i128`/`u128`, `[]T` (tableau), `[N]T` (tableau fixe), `map[K]V`, `?T` (option), `!T` (résultat), `chan T`, `&T` (référence).

## Variables et constantes

```v ignore
x := 42              // declare, type inferred
mut y := 0           // mutable
y = 1                // assign
mut a, mut b := 1, 2 // several at once
_, z := two_values() // discard one
const answer = 42    // compile-time constant
```

## Littéraux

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

## Flux de contrôle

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

## Options, résultats et erreurs

```v ignore
fn find() ?int { return none }
fn load() !string { return error('failed') }

x := find() or { 0 }                 // default on none
y := load() or { return error('no: ${err}') }  // on error
```

## Match sur les types

```v ignore
type Shape = Circle | Square

match shape {
	Circle { println(shape.radius) }  // smart cast
	Square { println(shape.side) }
}
```

## Attributs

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

Les attributs se placent juste au-dessus de la déclaration. Le V récent en a ajouté plusieurs, dont `@[soa]` pour les champs de struct et `@[assert_continues]` pour les tests.

## À la compilation (`$`)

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

## Commentaires

```v ignore
// a line comment
/*
a block comment
   /* it can be nested */
*/
```

## Tout assembler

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

## Suivant

[Annexe D : Vue d'ensemble de la bibliothèque standard](appendix-d-stdlib-overview.md)
