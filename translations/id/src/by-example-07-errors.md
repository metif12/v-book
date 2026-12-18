# Error: Option dan Result

V tidak punya exception. Sebuah nilai entah ada (`?T`) atau pemanggilannya gagal (`!T`), dan kompiler mewajibkan Anda menanganinya. Lihat [Penanganan Error](ch09-error-handling.md).

## Option: nilai yang mungkin hilang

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

## Result: nilai atau error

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

## Mempropagasi dengan ?

`?` di dalam fungsi yang mengembalikan `!T` meneruskan kegagalan ke atas rantai pemanggilan:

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

## Memeriksa error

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

## Berikutnya

[Generics dan Comptime](by-example-08-generics-and-comptime.md).
