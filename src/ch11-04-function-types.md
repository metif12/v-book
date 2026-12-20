# Function Types

A `type` declaration can name a function signature, which makes a callback's shape part of the function's type:

```v
type Filter = fn (int) bool

fn keep(xs []int, f Filter) []int {
	mut out := []int{}
	for x in xs {
		if f(x) {
			out << x
		}
	}
	return out
}

fn is_even(x int) bool {
	return x % 2 == 0
}

fn main() {
	println(keep([1, 2, 3, 4], is_even)) // [2, 4]
}
```

V duck-types function types: any function with a compatible signature can be passed where `Filter` is expected, with no cast. `Filter(is_even)` is allowed but purely informational.
