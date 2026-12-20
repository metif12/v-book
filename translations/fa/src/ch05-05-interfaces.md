# اینترفیس‌ها

An interface names the fields and methods a type must have to be used in its place. V has no `implements` boilerplate: a type satisfies an interface by having the matching fields and methods, and the compiler checks it where the value is used.

## The basics

```v
struct Dog {
	breed string
}

fn (d Dog) speak() string {
	return 'woof'
}

struct Cat {
	breed string
}

fn (c Cat) speak() string {
	return 'meow'
}

// Unlike Go, but like TypeScript, a V interface can declare fields too.
interface Speaker {
	breed string
	speak() string
}

fn main() {
	dog := Dog{'Leonberger'}
	cat := Cat{'Siamese'}
	mut speakers := []Speaker{}
	speakers << dog
	speakers << cat
	for s in speakers {
		println('a ${s.breed} says: ${s.speak()}')
	}
}
```

`[]Speaker` holds values of different concrete types, and each call dispatches on the value's real type. Any type with a `breed` field and a `speak() string` method fits - nothing declares the relationship.

## Implementing an interface

A type implements an interface by implementing its methods and fields. An interface can also require mutable methods:

```v
interface Foo {
	write(string) string
}

interface Bar {
mut:
	write(string) string
}

struct MyStruct {}

fn (s MyStruct) write(a string) string {
	return a
}

fn use_foo(s Foo) {
	println(s.write('Foo'))
}

fn main() {
	s := MyStruct{}
	use_foo(s)
	// use_bar(s) would not compile: MyStruct does not implement Bar,
	// because its write has a value receiver.
}
```

An optional `implements` keyword states the intent explicitly, and the compiler then checks it on the struct declaration:

```v
struct PathError implements IError {
	Error
	path string
}

fn (err PathError) msg() string {
	return 'Failed to open path: ${err.path}'
}
```

## Casting: `is` and smart cast

A value stored in an interface can be tested for its concrete type. Inside the branch, V casts it for you:

```v
interface Something {}

struct Dog {
	breed string
}

fn (d Dog) speak() string {
	return 'woof'
}

fn announce(s Something) {
	if s is Dog {
		println('a ${s.breed} dog says ${s.speak()}') // s is a Dog here
	} else {
		println('something else')
	}
}

fn main() {
	announce(Dog{'Leonberger'})
}
```

The empty interface `Something {}` accepts every value, which makes it the V spelling of "any type" - use `is` before touching anything specific.

## Interfaces versus sum types

Both hold one of several types, and the difference is who decides the set:

- A **sum type** (`type Shape = Circle | Square`) is closed: the variants are listed next to the type, and `match` must handle all of them. It is a value type, and adding a variant touches the `match` sites.
- An **interface** is open: any type that has the right members fits, even a type from another module. It is a pointer-backed value at run time, and `is` is a test rather than an exhaustive match.

Reach for a sum type when the variants are known and should be handled exhaustively, and for an interface when the point is extensibility - an HTTP handler, a logger, a storage backend.

## Common mistakes

- **A missing field is a missing interface.** Declaring `breed string` in the interface makes it part of the contract, not just a method set.
- **Receiver mutability is part of the contract.** A method in the interface's `mut:` section needs a `mut` receiver in the implementing type.
- **An empty interface erases the type.** Test with `is` before calling concrete members.
- **Interfaces hold references at run time.** A struct stored in an interface is boxed; mutating the original afterwards does not change what the interface holds.

## Reference

| Form | Meaning |
|---|---|
| `interface Name { ... }` | Fields and methods a type must have |
| `mut:` inside the interface | Those methods require a `mut` receiver |
| `struct S implements I` | Optional explicit declaration, checked at compile time |
| `s is T` | Test the concrete type, with a smart cast in the branch |
| `I(value)` | Explicit conversion of a value to the interface |

## Exercises

1. Give `Dog` and `Cat` a `name` field, add it to `Speaker`, and print it through the interface.
2. Write a `Shape` interface with an `area() f64` method, implement it for a circle and a square, and sum the areas of a `[]Shape`.
3. Change `Something` into a sum type over `Dog` and `Cat`, then rewrite `announce` with `match` and compare how the code reads.

## Next

[Chapter 6: Enums and Sum Types](ch06-enums-and-sum-types.md) covers the closed version of the same idea.
