# Fungsi dan Closure

Sebuah fungsi adalah `fn name(args) return_type { ... }`. Detailnya ada di [Fungsi](ch03-03-functions.md) dan [Fitur Fungsional](ch13-functional-features.md).

## Sebuah fungsi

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

## Memutasi argumen

Argumen bersifat immutable kecuali ditandai `mut`, dan pemanggil menandai pemanggilannya:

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

## Mengembalikan beberapa nilai

Kembalikan sebuah struct ketika satu nilai tidak cukup:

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

## Closure

Closure mencantumkan apa yang ditangkapnya, dan tangkapan itu adalah salinan:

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

## Fungsi sebagai nilai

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

## Berikutnya

[Struct, Enum dan Match](by-example-05-structs-and-enums.md).
