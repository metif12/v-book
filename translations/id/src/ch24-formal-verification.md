# Chapter 24: Formal Verification and V

## What formal verification is

Testing shows that a property holds for the cases you tried. Formal
verification shows that it holds for **every** execution, by reasoning about
the program as a mathematical object. The usual ingredients are a
specification (preconditions, postconditions, invariants), a model of the
program's semantics, and a tool that proves the specification follows - a type
checker, a model checker, an SMT solver or a proof assistant.

## Where V stands

V has **no formal verifier**: no `requires`/`ensures` contracts, no loop
invariants, no SMT integration, no proof assistant. What it has is a set of
checks that eliminate whole classes of bugs at compile time - lightweight
verification you get without writing a proof:

| Guarantee | Mechanism |
|---|---|
| Every value has a type | Static typing, no implicit conversions |
| No null dereference | `?T` options |
| Failures are handled | `!T` results |
| Closed sets are handled | Sum types and exhaustive `match` |
| No use after move (opt-in) | `-ownership` |
| Type-specific code is valid | `$if` with `$compile_error` |
| Invariants at boundaries | `assert` and tests |

## Exhaustiveness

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

## Compile-time guards

`$if` runs while compiling, and `$compile_error` turns a violated condition
into a build failure - a simple form of contract on generic code:

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## Invariants with assert

`assert` states an invariant that must hold where it is written. It is checked
at run time (and removed in `-prod` builds), so it documents and catches bugs
at boundaries - it does not prove the invariant.

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## Ownership checking

`v -ownership` is an opt-in static analysis that rejects using a value after it
has been moved - a use-after-free caught at compile time:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

See [Garbage Collection](ch04-02-garbage-collection.md) for the modes.

## Designing for verification

- **Make illegal states unrepresentable.** Prefer a sum type to a struct full
  of flags that can contradict each other.
- **Validate at the boundary, then trust the type.** Parse input once into
  types that cannot be wrong.
- **Assert what you believe.** An `assert` that never fires is documentation;
  one that fires is a bug found early.
- **Test properties, not just examples.** "For every list, sorting twice equals
  sorting once" catches more than one sample.
- **Turn on the checkers you have** (`-ownership`, `-race` for concurrency
  tests).

## What V cannot prove today

- Function contracts and loop invariants.
- The absence of integer overflow - arithmetic wraps silently.
- Data-race freedom - `-race` detects races at run time, it does not prove
  their absence.
- Termination.

## Reference

| You want | V gives you |
|---|---|
| A property for all values of an enum | Exhaustive `match` |
| No null crashes | `?T` |
| Handled errors | `!T` |
| A compile-time precondition | `$if` + `$compile_error` |
| A run-time invariant | `assert` |
| A move checked statically | `-ownership` |
| A race found while testing | `-race` |

## Exercises

1. Write a `match` over an enum of three shapes and add a fourth variant - read the compiler error.
2. Write a generic function whose `$else` branch calls `$compile_error`, and try to instantiate it with `bool`.
3. Add an `assert` to a function that computes a maximum, and explain what input would break it.

## Next

[Appendix A: Keywords](appendix-a-keywords.md)
