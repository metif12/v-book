# خرابیاں: Option اور Result

V میں exceptions نہیں ہیں۔ قدر یا موجود ہوتی ہے (`?T`) یا کال ناکام ہو جاتی ہے (`!T`)،
اور کمپائلر آپ سے اسے سنبھالنا لازم کرتا ہے۔ [خرابی کی عاملہ کاری](ch09-error-handling.md) دیکھیں۔

## Option: ایسی قدر جو غائب ہو سکتی ہے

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

## Result: قدر یا خرابی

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

## ? کے ساتھ آگے بھیجنا

`!T` واپس کرنے والے فنکشن کے اندر `?` ناکامی کو کال چین میں اوپر بھیج دیتا ہے:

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

## خرابی کا معائنہ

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

## اگلا

[جنرکس اور کمپ ٹائم](by-example-08-generics-and-comptime.md)۔
