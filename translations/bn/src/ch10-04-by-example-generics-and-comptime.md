# জেনেরিক্স এবং কম্পটাইম

টাইপটি একবার লিখুন, বা কম্পাইলারকে আপনার জন্য এটি আনরোল করতে দিন। [জেনেরিক্স](ch10-generics.md) আর [অ্যাডভান্সড ফিচার](ch12-advanced-features.md) দেখুন।

## একটি জেনেরিক ফাংশন

```v
fn first[T](items []T) T {
	return items[0]
}

fn main() {
	println(first([1, 2, 3]))
	println(first(['a', 'b']))
}
```
```output
1
a
```

## একটি জেনেরিক struct

```v
struct Box[T] {
	value T
}

fn (b Box[T]) get() T {
	return b.value
}

fn main() {
	b := Box[int]{ value: 42 }
	println(b.get())
}
```
```output
42
```

## ফিল্ডের উপর কম্পাইল-টাইম লুপ

`$for field in T.fields` প্রতিটি ফিল্ডের জন্য বডিটি একবার আনরোল করে, আর `value := u.$(field.name)` এমন একটি ফিল্ড পড়ে যার নাম কেবল কম্পাইল টাইমে জানা যায়:

```v
struct User {
	name  string
	admin bool
}

fn describe(u User) {
	$for field in User.fields {
		value := u.$(field.name)
		println('${field.name} = ${value}')
	}
}

fn main() {
	describe(User{ name: 'Ada', admin: true })
}
```
```output
name = Ada
admin = true
```

## কম্পাইল-টাইম কন্ডিশন

`$if` একটি শাখা রাখে আর অন্যটি সরিয়ে দেয়, C জেনারেট হওয়ার আগেই:

```v
fn main() {
	$if debug {
		println('debug build')
	} $else {
		println('release build')
	}
}
```
```output
release build
```

## পরবর্তী

[অধ্যায় 11: ফাংশনাল ফিচার](ch11-functional-features.md)।
