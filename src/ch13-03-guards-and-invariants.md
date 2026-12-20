# Guards and Invariants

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

## Make the constructor the only door

An invariant is easiest to keep when one function owns it: the struct is built
only through a constructor that validates, and the rest of the program trusts
the type.

```v
struct Temperature {
	kelvin f64
}

fn temperature(celsius f64) !Temperature {
	if celsius < -273.15 {
		return error('below absolute zero')
	}
	return Temperature{kelvin: celsius + 273.15}
}

fn main() {
	t := temperature(20.0) or { panic(err) }
	println(t.kelvin)
	if bad := temperature(-300.0) {
		println(bad.kelvin)
	} else {
		println(err)
	}
}
```
```output
293.15
below absolute zero
```

`Temperature` cannot hold an impossible value: the field is private, and every
way in goes through `temperature`. The caller's `if` is the second half of the
contract - a `!Temperature` says "this may fail", so the compiler will not let
you ignore the failure.
