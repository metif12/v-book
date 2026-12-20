# Generics and Comptime

Write the type once, or let the compiler unroll it for you. See
[Generics](ch10-generics.md) and [Advanced Features](ch12-advanced-features.md).

## A generic function

```v
fn first[T](items []T) T {
	return items[0]
}

fn main() {
	println(first([1, 2, 3]))
	println(first(['a', 'b']))
}
```
```output
1
a
```

## A generic struct

```v
struct Box[T] {
	value T
}

fn (b Box[T]) get() T {
	return b.value
}

fn main() {
	b := Box[int]{ value: 42 }
	println(b.get())
}
```
```output
42
```

## Compile-time loops over fields

`$for field in T.fields` unrolls the body once per field, and
`value := u.$(field.name)` reads a field whose name is only known at compile
time:

```v
struct User {
	name  string
	admin bool
}

fn describe(u User) {
	$for field in User.fields {
		value := u.$(field.name)
		println('${field.name} = ${value}')
	}
}

fn main() {
	describe(User{ name: 'Ada', admin: true })
}
```
```output
name = Ada
admin = true
```

## Compile-time conditions

`$if` keeps one branch and removes the other before C is generated:

```v
fn main() {
	$if debug {
		println('debug build')
	} $else {
		println('release build')
	}
}
```
```output
release build
```

## Next

[Chapter 11: Functional Features](ch11-functional-features.md).
