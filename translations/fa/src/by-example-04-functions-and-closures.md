# توابع و کلوزرها

یک تابع به شکل `fn name(args) return_type { ... }` است. جزئیات در [توابع](ch03-03-functions.md) و [ویژگی‌های تابعی](ch13-functional-features.md) است.

## یک تابع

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

## تغییر یک آرگومان

آرگومان‌ها غیرقابل تغییرند مگر با `mut` علامت‌گذاری شوند، و فراخواننده در محل فراخوانی آن را علامت می‌زند:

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

## بازگرداندن چند مقدار

وقتی یک مقدار کافی نیست، یک struct برگردانید:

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

## کلوزرها

یک کلوزر فهرست می‌کند چه چیزی را می‌گیرد، و گرفتن یک کپی است:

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

## توابع به‌عنوان مقدار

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

## بعدی

[struct ها، enum ها و match](by-example-05-structs-and-enums.md).
