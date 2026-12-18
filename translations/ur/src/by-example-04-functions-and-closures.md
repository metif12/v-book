# فنکشنز اور کلوزرز

فنکشن `fn name(args) return_type { ... }` ہوتا ہے۔ تفصیلات
[فنکشنز](ch03-03-functions.md) اور [فنکشنل خصوصیات](ch13-functional-features.md) میں ہیں۔

## ایک فنکشن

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

## دلیل کو بدلنا

دلائل ناقابلِ تبدیلی ہیں جب تک `mut` سے نشان زد نہ ہوں، اور کال کرنے والا کال کو نشان زد کرتا ہے:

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

## متعدد قدریں واپس کرنا

جب ایک قدر کافی نہ ہو تو struct واپس کریں:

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

## کلوزرز

کلوزر درج کرتا ہے کہ وہ کیا پکڑتا ہے، اور پکڑی گئی چیز ایک نقل ہوتی ہے:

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

## فنکشنز بطور قدریں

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

## اگلا

[structs، enums اور match](by-example-05-structs-and-enums.md)۔
