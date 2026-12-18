# ফাংশন এবং ক্লোজার

একটি ফাংশন হল `fn name(args) return_type { ... }`। বিস্তারিত আছে [ফাংশন](ch03-03-functions.md) আর [ফাংশনাল ফিচার](ch13-functional-features.md)-এ।

## একটি ফাংশন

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

## আর্গুমেন্ট মিউটেট করা

আর্গুমেন্ট `mut` চিহ্নিত না থাকলে অপরিবর্তনীয়, আর কলারই কলটিতে তা চিহ্নিত করে:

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

## একাধিক মান রিটার্ন করা

একটি মান যথেষ্ট না হলে struct রিটার্ন করুন:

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

## ক্লোজার

একটি ক্লোজার তালিকা করে সে কী ক্যাপচার করে, আর ক্যাপচারটি একটি কপি:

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

## মান হিসেবে ফাংশন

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

## পরবর্তী

[struct, enum এবং match](by-example-05-structs-and-enums.md)।
