# الدوال والإغلاقات

الدالة هي `fn name(args) return_type { ... }`. والتفاصيل في
[الدوال](ch03-03-functions.md) و[الميزات الوظيفية](ch13-functional-features.md).

## دالة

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

## تغيير معامل

المعاملات غير قابلة للتغيير ما لم تُعلَّم بـ `mut`، والمستدعي يعلّم الاستدعاء:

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

## إعادة عدة قيم

أعِد struct عندما لا تكفي قيمة واحدة:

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

## الإغلاقات

الإغلاق (closure) يسرد ما يلتقطه، والالتقاط نسخة:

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

## الدوال كقيم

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

## التالي

[Structs وEnums والمطابقة](by-example-05-structs-and-enums.md).
