# फ़ंक्शन और क्लोज़र्स

एक फ़ंक्शन `fn name(args) return_type { ... }` होता है। ब्यौरे [फ़ंक्शन](ch03-03-functions.md) और [फ़ंक्शनल फ़ीचर्स](ch13-functional-features.md) में हैं।

## एक फ़ंक्शन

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

## आर्ग्युमेंट बदलना

आर्ग्युमेंट्स इम्यूटेबल हैं जब तक `mut` से चिह्नित न किए जाएँ, और कॉलर कॉल को चिह्नित करता है:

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

## कई वैल्यू लौटाना

जब एक वैल्यू काफ़ी न हो तो struct लौटाएँ:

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

## क्लोज़र्स

क्लोज़र सूचीबद्ध करता है कि वह क्या कैप्चर करता है, और कैप्चर एक कॉपी होती है:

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

## फ़ंक्शन वैल्यू के रूप में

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

## अगला

[Structs, Enums और Match](by-example-05-structs-and-enums.md)।
