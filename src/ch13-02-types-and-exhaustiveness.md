# Types and Exhaustiveness

An enum plus `match` makes a missing case a compile error:

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

Add a fourth variant and this function stops compiling until every `match`
handles it. That is a proof by construction: the compiler refuses the
incomplete program.

## Options instead of null

The type system forces the missing case to be handled:

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

There is no way to use the value without deciding what `none` means.

## Sum types are exhaustive too

An enum is a closed set of constants; a sum type is a closed set of types.
`match` checks both the same way:

```v
type Shape = Circle | Square

struct Circle {
	radius f64
}

struct Square {
	side f64
}

fn area(s Shape) f64 {
	return match s {
		Circle { s.radius * s.radius * 3.14 }
		Square { s.side * s.side }
	}
}

fn main() {
	println(area(Circle{radius: 2.0}))
	println(area(Square{side: 3.0}))
}
```
```output
12.56
9.0
```

Inside a branch the value is narrowed: `s.radius` exists only in the `Circle`
branch. Leave one type out and the compiler names it:

```v ignore
fn area(s Shape) f64 {
	return match s {
		Circle { s.radius * s.radius * 3.14 }
	}
}
```

```text
error: match must be exhaustive (add match branches for: `Square` or `else {}` at the end)
```

The suggestion is the important part: `else {}` would silence the error, and it
is exactly what a proof-oriented style avoids - an `else` branch reopens the set
and turns a compile error into a run-time surprise.
