# Funktionen und Closures

Eine Funktion ist `fn name(args) return_type { ... }`. Die Details stehen in
[Funktionen](ch03-03-functions.md) und
[Funktionale Merkmale](ch11-functional-features.md).

## Eine Funktion

```v
fn add(a int, b int) int {
	return a + b
}

fn main() {
	println(add(2, 3))
}
```
```output
5
```

## Ein Argument verändern

Argumente sind unveränderlich, sofern sie nicht mit `mut` markiert sind, und
der Aufrufer markiert den Aufruf:

```v
fn double(mut nums []int) {
	for i in 0 .. nums.len {
		nums[i] *= 2
	}
}

fn main() {
	mut nums := [1, 2, 3]
	double(mut nums)
	println(nums)
}
```
```output
[2, 4, 6]
```

## Mehrere Werte zurückgeben

Geben Sie ein Struct zurück, wenn ein Wert nicht reicht:

```v
struct Div {
	quotient  int
	remainder int
}

fn divide(a int, b int) Div {
	return Div{ quotient: a / b, remainder: a % b }
}

fn main() {
	d := divide(17, 5)
	println('${d.quotient} remainder ${d.remainder}')
}
```
```output
3 remainder 2
```

## Closures

Eine Closure listet auf, was sie erfasst, und die Erfassung ist eine Kopie:

```v
fn make_counter() fn () int {
	mut count := 0
	return fn [mut count] () int {
		count++
		return count
	}
}

fn main() {
	counter := make_counter()
	println(counter())
	println(counter())
}
```
```output
1
2
```

## Funktionen als Werte

```v
fn apply(f fn (int) int, n int) int {
	return f(n)
}

fn square(n int) int {
	return n * n
}

fn main() {
	println(apply(square, 5))
	println(apply(fn (n int) int { return n + 1 }, 5))
}
```
```output
25
6
```

## Weiter

[Kapitel 12: Fortgeschrittene Merkmale](ch12-advanced-features.md).
