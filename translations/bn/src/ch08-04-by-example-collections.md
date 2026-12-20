# কালেকশন

অ্যারে, ফিক্সড অ্যারে, ম্যাপ আর স্ট্রিং। অধ্যায়গুলো: [কালেকশন](ch08-collections.md) আর [স্ট্রিং](ch08-03-strings.md)।

## অ্যারে

```v
fn main() {
	mut nums := [3, 1, 2]
	nums << 4
	nums.sort()
	println(nums)
	println(nums.len)
	println(nums[0])
	println(nums[1..3])
}
```
```output
[1, 2, 3, 4]
4
1
[2, 3]
```

`<<` অ্যাপেন্ড করে, `[a..b]` স্লাইস করে, আর `sort()` জায়গাতেই সাজায়।

## নির্দিষ্ট আকারের অ্যারে

`[N]T`-এর দৈর্ঘ্য টাইপের মধ্যেই থাকে আর এটি একটি মান, রেফারেন্স নয়:

```v
fn main() {
	grid := [3]int{}
	println(grid.len)
	println(grid)
}
```
```output
3
[0, 0, 0]
```

## ম্যাপ

```v
fn main() {
	mut ages := map[string]int{}
	ages['ada'] = 36
	ages['linus'] = 56
	println(ages['ada'])
	println('linus' in ages)
	ages.delete('linus')
	println(ages.len)
}
```
```output
36
true
1
```

ম্যাপের ইটারেশন ক্রম স্থির নয়, তাই ম্যাপ নিজেই প্রিন্ট করা এড়িয়ে চলুন।

## স্ট্রিং

```v
fn main() {
	s := 'Hello, V'
	println(s.len)
	println(s.to_upper())
	println(s.contains('V'))
	println(s.split(', '))
	println(s.replace('V', 'World'))
}
```
```output
8
HELLO, V
true
['Hello', 'V']
Hello, World
```

## স্ট্রিং তৈরি করা

```v
import strings

fn main() {
	mut sb := strings.new_builder(16)
	for word in ['V', 'is', 'fast'] {
		sb.write_string(word)
		sb.write_string(' ')
	}
	println(sb.str().trim_space())
}
```
```output
V is fast
```

## পরবর্তী

[অধ্যায় 9: এরর হ্যান্ডলিং](ch09-error-handling.md)।
