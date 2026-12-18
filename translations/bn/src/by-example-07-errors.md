# এরর: Option এবং Result

V-তে exception নেই। একটি মান হয় আছে (`?T`), নয়তো কলটি ব্যর্থ হয়েছে (`!T`), আর কম্পাইলার আপনাকে তা হ্যান্ডেল করা বাধ্যতামূলক করে। [এরর হ্যান্ডলিং](ch09-error-handling.md) দেখুন।

## Option: এমন মান যা অনুপস্থিত থাকতে পারে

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

## Result: একটি মান বা একটি এরর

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

## ? দিয়ে প্রপাগেট করা

`!T` রিটার্ন করে এমন ফাংশনের ভেতরে `?` ব্যর্থতাটি কল চেইনের উপরে পাঠিয়ে দেয়:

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

## এররটি পরীক্ষা করা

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

## পরবর্তী

[জেনেরিক্স এবং কম্পটাইম](by-example-08-generics-and-comptime.md)।
