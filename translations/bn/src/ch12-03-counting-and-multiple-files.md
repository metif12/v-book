# Counting and Multiple Files

সহজ সংস্করণ দুইভাবে ভুল। নিউলাইনে শেষ হওয়া ফাইলের জন্য `split('\n')` একটি বাড়তি লাইন গোনে, আর `split(' ')` দুই স্পেসের প্রতিটি ধারাকে খালি শব্দ ধরে:

```v
fn main() {
	text := 'the quick brown fox\njumps over the lazy dog\n'
	println(text.split('\n').len)
	println(text.split_into_lines().len)
	println(text.split(' ').len)
	println(text.fields().len)
	println(text.len)
}
```
```output
3
2
8
9
44
```

`split_into_lines()` লাইন শেষে ভাগ করে আর খালি শেষ লাইন বানায় না। `fields()` হোয়াইটস্পেসের যেকোনো ধারায় ভাগ করে - স্পেস, ট্যাব, নিউলাইন। স্ট্রিংয়ে `len` একটি ফিল্ড: বাইটের সংখ্যা।

কাউন্টারগুলো একটি struct-এ মোড়ান যাতে প্রোগ্রামের বাকি অংশ সেগুলো এক মান হিসেবে পাঠাতে পারে:

```v
struct Stats {
mut:
	lines int
	words int
	chars int
}

fn count(text string) Stats {
	normalized := text.replace('\r\n', '\n')
	return Stats{
		lines: normalized.split_into_lines().len
		words: normalized.fields().len
		chars: text.len
	}
}

fn main() {
	s := count('one two\nthree\n')
	println('${s.lines} ${s.words} ${s.chars}')
}
```
```output
2 3 14
```

গোনার আগে `replace` Windows লাইন শেষ স্বাভাবিক করে। এটি সৌন্দর্যের জন্য নয়: `split_into_lines()` `\r` সরায়, কিন্তু `fields()` নয়, তাই CRLF ফাইলে প্রতিটি শব্দের শেষে `\r` লেগে থাকত।

## ধাপ ৪: অনেক ফাইল, আর যে এরর রান থামায় না

একটি `for` লুপ আর `or` ব্লকে `continue` স্বাভাবিক CLI আচরণ দেয়: খারাপ ফাইল রিপোর্ট করুন, ভালোগুলো চালিয়ে যান:

```v
import os

fn main() {
	os.write_file('a.txt', 'one two\nthree\n') or { panic(err) }
	for path in ['a.txt', 'missing.txt'] {
		text := os.read_file(path) or {
			println('cannot read ${path}')
			continue
		}
		println('${path}: ${text.len} bytes')
	}
}
```
```output
a.txt: 14 bytes
cannot read missing.txt
```

এররের জন্য `exit(1)` হবে প্রোডাকশনের পছন্দ, কিন্তু মাঝপথে বেরিয়ে গেলে বাকি ফাইল বাদ পড়ত, তাই টুল ব্যর্থতা লিপিবদ্ধ করে শেষে বেরিয়ে যায়।

## ধাপ ৫: stdin আর exit কোড

ফাইল আর্গুমেন্ট না থাকলে একটি Unix filter স্ট্যান্ডার্ড ইনপুট পড়ে।
`os.get_raw_stdin()` কাঁচা বাইট ফেরত দেয়; `bytestr()` সেগুলোকে স্ট্রিং বানায়। ব্লকটি `v no_run` কারণ এটি ইনপুট শেষ হওয়া পর্যন্ত অপেক্ষা করে - পাইপ দিয়ে চালান, ইন্টারঅ্যাকটিভভাবে নয়:

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

`echo 'one two' | wordcount`-এর মতো পাইপড ইনপুট এটিকে খায়। মনে রাখবেন `get_raw_stdin` ইনপুট শেষ হওয়া পর্যন্ত অপেক্ষা করে - এটি পাইপ আর রিডাইরেক্টের জন্য, প্রম্পটের জন্য নয়। ইন্টারঅ্যাকটিভ প্রশ্নের জন্য বদলে `os.input('name? ')` আছে।

Exit কোডই CLI-র শেলকে সাফল্য জানানোর উপায়। `exit(0)` মানে সাফল্য, যেকোনো non-zero মান ব্যর্থতা, আর শেল সংখ্যাটি দেখে: V প্রোগ্রামে `exit(3)` হলে `$LASTEXITCODE` (PowerShell) বা `$?` (sh) হয় 3। `exit`-এর পরে কোড পৌঁছানো যায় না, আর কম্পাইলার তা নিয়ে ওয়ার্নিং দেয়।
