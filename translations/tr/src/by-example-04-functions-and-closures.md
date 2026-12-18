# Fonksiyonlar ve Closure'lar

Bir fonksiyon `fn name(args) return_type { ... }` şeklindedir. Ayrıntılar [Fonksiyonlar](ch03-03-functions.md) ve [Fonksiyonel Özellikler](ch13-functional-features.md) içinde.

## Bir fonksiyon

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

## Bir argümanı değiştirmek

Argümanlar `mut` olarak işaretlenmedikçe değişmezdir ve çağıran, çağrıyı işaretler:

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

## Birden çok değer döndürmek

Tek bir değer yetmediğinde bir struct döndürün:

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

## Closure'lar

Bir closure neyi yakaladığını listeler ve yakalama bir kopyadır:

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

## Değer olarak fonksiyonlar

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

## Sonraki

[Struct'lar, Enum'lar ve Match](by-example-05-structs-and-enums.md).
