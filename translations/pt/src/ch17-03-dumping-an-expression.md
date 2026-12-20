# Despejar uma expressão

`dump(expr)` prints the source location, the expression and its value, and returns the value, so it can wrap anything:

```v
fn main() {
	x := 21
	println(dump(x * 2))
}
```

It is a quick trace when a debugger is more than the problem needs.
