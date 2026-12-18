# Hello World

Every V program starts somewhere. This page is the whole ritual, by example -
see [Hello, World!](ch01-02-hello-world.md) for the prose.

## The smallest program

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main` is the entry point, and `println` writes one line to standard output.

## Values in the line

String interpolation uses `${...}` inside single quotes:

```v
fn main() {
	name := 'V'
	println('Hello, ${name}!')
	println('2 + 3 = ${2 + 3}')
}
```
```output
Hello, V!
2 + 3 = 5
```

## Comments

```v
// A comment on its own line.
fn main() {
	/* A block comment
	   can span lines. */
	println('still runs') // and one at the end of a line
}
```
```output
still runs
```

## Statements run in order

Braces group statements, there are no semicolons, and `main` runs them top to
bottom:

```v
fn main() {
	println('first')
	println('second')
}
```
```output
first
second
```

## Next

Continue with [Variables and Types](by-example-02-variables-and-types.md), or
read [Chapter 1: Getting Started](ch01-getting-started.md) for the full story.
