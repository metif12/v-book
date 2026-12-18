# خطاها: Option و Result

V استثنا ندارد. یک مقدار یا آنجاست (`?T`) یا فراخوانی شکست خورده است (`!T`)، و کامپایلر شما را مجبور می‌کند مدیریتش کنید. [مدیریت خطا](ch09-error-handling.md) را ببینید.

## Option: مقداری که ممکن است غایب باشد

```v
fn find(items []int, needle int) ?int {
	for i, item in items {
		if item == needle {
			return i
		}
	}
	return none
}

fn main() {
	println(find([10, 20, 30], 20) or { -1 })
	println(find([10, 20, 30], 99) or { -1 })
}
```
```output
1
-1
```

## Result: یک مقدار یا یک خطا

```v
fn half(n int) !int {
	if n % 2 != 0 {
		return error('cannot halve an odd number')
	}
	return n / 2
}

fn main() {
	println(half(10) or { 0 })
	println(half(7) or { 0 })
}
```
```output
5
0
```

## انتشار با ?

`?` داخل تابعی که `!T` برمی‌گرداند، شکست را در زنجیره فراخوانی به بالا می‌فرستد:

```v
fn half(n int) !int {
	if n % 2 != 0 {
		return error('odd')
	}
	return n / 2
}

fn halve_twice(n int) !int {
	a := half(n)!
	return half(a)!
}

fn main() {
	println(halve_twice(8) or { -1 })
	println(halve_twice(7) or { -1 })
}
```
```output
2
-1
```

## بررسی خطا

```v
fn risky(n int) !int {
	if n < 0 {
		return error('negative: ${n}')
	}
	return n
}

fn main() {
	if value := risky(-1) {
		println(value)
	} else {
		println('failed: ${err.msg()}')
	}
}
```
```output
failed: negative: -1
```

## بعدی

[ژنریک‌ها و comptime](by-example-08-generics-and-comptime.md).
