# অনুশীলনী

প্রতিটি অনুশীলনী যে অধ্যায়ের, তার নাম দেয়। সমাধান পড়ার আগে সমস্যাটি চেষ্টা করুন — সমাধানটি সেই অধ্যায়ে যেভাবে লেখা হত সেভাবেই লেখা, আর দুটো তুলনা করাই মূল কথা।

## শুরু করা

**1. মোড়ানো হ্যালো।** এমন প্রোগ্রাম লিখুন যা প্রথম কমান্ড-লাইন আর্গুমেন্ট প্রিন্ট করে, না থাকলে `hello`। *(অধ্যায় 1)*

```v
import os

fn main() {
	name := if os.args.len > 1 { os.args[1] } else { 'hello' }
	println(name)
	assert name in ['hello', 'world']
}
```
```output
hello
```

**2. একটি আয়তক্ষেত্র।** `w` আর `h` সহ `Rect` struct লিখুন, আর `area() int` ও `is_square() bool` মেথড। *(অধ্যায় 5)*

```v
struct Rect {
	w int
	h int
}

fn (r Rect) area() int {
	return r.w * r.h
}

fn (r Rect) is_square() bool {
	return r.w == r.h
}

fn main() {
	square := Rect{
		w: 3
		h: 3
	}
	wide := Rect{
		w: 4
		h: 2
	}
	assert square.is_square()
	assert !wide.is_square()
	assert wide.area() == 8
}
```

## সাধারণ ধারণা

**3. FizzBuzz, একবার।** ১ থেকে ১৫ সংখ্যা প্রিন্ট করুন, ৩-এর গুণিতকে `fizz`, ৫-এর গুণিতকে `buzz`, আর দুইয়ের গুণিতকে `fizzbuzz` দিয়ে বদলে। *(অধ্যায় 3)*

```v
fn main() {
	mut out := []string{}
	for i in 1 .. 16 {
		out << if i % 15 == 0 {
			'fizzbuzz'
		} else if i % 3 == 0 {
			'fizz'
		} else if i % 5 == 0 {
			'buzz'
		} else {
			i.str()
		}
	}
	println(out.join(' '))
	assert out[2] == 'fizz'
	assert out[14] == 'fizzbuzz'
}
```
```output
1 2 fizz 4 buzz fizz 7 8 fizz buzz 11 fizz 13 14 fizzbuzz
```

**4. শব্দ গোনা।** এমন ফাংশন লিখুন যা একটি বাক্য নিয়ে কেস উপেক্ষা করে শব্দ থেকে সংখ্যার ম্যাপ ফেরত দেয়। *(অধ্যায় 8)*

```v
import strings

fn word_counts(sentence string) map[string]int {
	mut counts := map[string]int{}
	for word in sentence.split(' ') {
		key := word.trim_string_right('!').to_lower()
		if key != '' {
			counts[key]++
		}
	}
	return counts
}

fn main() {
	counts := word_counts('The cat the Cat!')
	assert counts['the'] == 2
	assert counts['cat'] == 2
	assert counts.len == 2
}
```

## মেমোরি

**9. কপি নাকি ভাগ?** চালানোর আগে প্রতিটি লাইন অনুমান করুন: কপি বদলালে মূলটা বদলায় কি? *(অধ্যায় 4)*

```v
struct Point {
mut:
	x int
}

fn main() {
	p := Point{x: 1}
	mut q := p
	q.x = 2
	println('${p.x} ${q.x}')
	mut arr := [1, 2]
	mut other := arr
	other[0] = 99
	println(arr)
	println(other)
}
```
```output
1 2
[99, 2]
[99, 2]
```

struct একটি মান: `q` একটি কপি। অ্যারে ভেরিয়েবল ভাগ করা ডেটার দিকে pointer হেডার: `other[0] = 99` `arr`-এর মধ্য দিয়েও দেখা যায়।

## Module আর টাইপ

**5. একটি ট্রাফিক লাইট।** ট্রাফিক লাইটকে enum হিসেবে মডেল করুন, এমন মেথডসহ যা পরের অবস্থা দেয়, আর এমন মেথড যা বলে পার হওয়া নিরাপদ কি না। *(অধ্যায় 6)*

```v
enum Light {
	red
	green
	amber
}

fn (l Light) next() Light {
	return match l {
		.red   { .green }
		.green { .amber }
		.amber { .red }
	}
}

fn (l Light) safe() bool {
	return l == .green
}

fn main() {
	mut l := Light.red
	assert !l.safe()
	l = l.next()
	assert l.safe()
	assert l.next() == .amber
}
```

**6. একটি জোটানো option।** `?int` ফাংশন লিখুন যা অ-সংখ্যাসূচক স্ট্রিংয়ের জন্য `none` দেয়, আর ডিফল্ট দিয়ে কল করুন। *(অধ্যায় 9)*

```v
fn parse(text string) ?int {
	if text.len == 0 {
		return none
	}
	for c in text {
		if c < `0` || c > `9` {
			return none
		}
	}
	return text.int()
}

fn main() {
	ok := parse('42') or { -1 }
	bad := parse('4x') or { -1 }
	empty := parse('') or { -1 }
	println('${ok} ${bad} ${empty}')
	assert ok == 42
	assert bad == -1
	assert empty == -1
}
```
```output
42 -1 -1
```

**10. একটি জেনেরিক স্ট্যাক।** `push(item T)` আর `pop() ?T` সহ `Stack[T]` লিখুন, তারপর `int` আর `string`-এর জন্য ব্যবহার করুন। *(অধ্যায় 10)*

```v
struct Stack[T] {
mut:
	items []T
}

fn (mut s Stack[T]) push(item T) {
	s.items << item
}

fn (mut s Stack[T]) pop() ?T {
	if s.items.len == 0 {
		return none
	}
	last := s.items[s.items.len - 1]
	s.items = s.items[..s.items.len - 1]
	return last
}

fn main() {
	mut ints := Stack[int]{}
	ints.push(1)
	ints.push(2)
	println(ints.pop() or { -1 })
	println(ints.pop() or { -1 })
	println(ints.pop() or { -1 })
	mut words := Stack[string]{}
	words.push('V')
	println(words.pop() or { '' })
}
```
```output
2
1
-1
V
```

`pop` `?T` ফেরত দেয়, তাই খালি স্ট্যাক `none` - আর কলের জায়গায় `or` ব্লক ঠিক করে এর অর্থ কী।

**11. কম্পাইল টাইমে ফিল্ডের নাম।** `$for` ব্যবহার করে struct-এর ফিল্ডের নাম ফেরত দেওয়া জেনেরিক ফাংশন লিখুন। *(অধ্যায় 12)*

```v
struct User {
	name string
	age  int
	seen bool
}

fn field_names[T]() []string {
	mut names := []string{}
	$for field in T.fields {
		names << field.name
	}
	return names
}

fn main() {
	println(field_names[User]())
}
```
```output
['name', 'age', 'seen']
```

`$for` কম্পাইলের সময় চলে, প্রতি ফিল্ডে একবার, আর চলমান প্রোগ্রাম থেকে মিলিয়ে যায়।

## কনকারেন্সি

**7. সমান্তরাল যোগ।** অ্যারের দুই অর্ধেক আলাদা থ্রেডে যোগ করুন, তারপর চ্যানেল দিয়ে ফলাফল মেলান। *(অধ্যায় 14)*

```v
fn sum(part []int, ch chan int) {
	mut total := 0
	for v in part {
		total += v
	}
	ch <- total
}

fn main() {
	ch := chan int{}
	for part in [[1, 2, 3], [4, 5, 6]] {
		spawn sum(part, ch)
	}
	total := <-ch + <-ch
	println('total ${total}')
	assert total == 21
}
```
```output
total 21
```

## একটি সম্পূর্ণ প্রোগ্রাম

**8. কমান্ড-লাইন শব্দ কাউন্টার।** এমন টুল লিখুন যা ফাইলের নাম নিয়ে তার লাইন, শব্দ আর অক্ষর গুনে একটি টেবিল প্রিন্ট করে। প্যানিক না করে অনুপস্থিত ফাইল সামলাতে হবে। *(অধ্যায় 22 ও 20)*

```v
import os

struct Stats {
mut:
	lines int
	words int
	chars int
}

fn stats_of(text string) Stats {
	mut s := Stats{}
	for line in text.split_into_lines() {
		s.lines++
		s.words += line.split(' ').filter(it != '').len
		s.chars += line.len + 1
	}
	return s
}

fn main() {
	path := 'stats.txt'
	os.write_file(path, 'one two\nthree\n') or { panic(err) }
	text := os.read_file(path) or { panic(err) }
	s := stats_of(text)
	println('lines ${s.lines} words ${s.words} chars ${s.chars}')
	assert s.lines == 2
	assert s.words == 3
	assert s.chars == 14
}
```
```output
lines 2 words 3 chars 14
```

## এরপর কোথায় যাবেন

উপরের অনুশীলনীগুলো ইচ্ছাকৃতভাবে ছোট; বইয়ের একটি অধ্যায় আরও তিনটি দিয়ে শেষ হয়, বিষয়ের আকার অনুযায়ী। এগুলো সহজ হয়ে গেলে পরের ধাপ আপনার নিজের একটি প্রজেক্ট: যে টুলটি আপনার কাছে থাকা উচিত, এমন একটি সার্ভার যা একটি প্রশ্নের উত্তর দেয়, বা অন্য ভাষার একটি ছোট প্রোগ্রামের পোর্ট।
