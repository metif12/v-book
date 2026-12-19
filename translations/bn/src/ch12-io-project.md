# অধ্যায় 12: I/O প্রজেক্ট: CLI টুল তৈরি

কমান্ড-লাইন টুল আসল প্রোগ্রামের সবচেয়ে ছোট কাজের আকৃতি: এটি আর্গুমেন্ট পড়ে, ফাইল খোলে, এরর সামলায়, আউটপুট লেখে, আর এমন এক্সিট কোড ফেরত দেয় যা শেল কাজে লাগাতে পারে। এই অধ্যায়ে একটি বানানো হবে - `wordcount`, `wc`-এর ছোট ক্লোন - আর এটি দিয়ে আগের অধ্যায়ের সবকিছু একসাথে অভ্যাস করা হবে।

শেষ হওয়া টুলটি ফাইল বা স্ট্যান্ডার্ড ইনপুটে লাইন, শব্দ আর অক্ষর গোনে, `-l`, `-w` আর `-c` ফ্ল্যাগ নেয়, একটি ফাইল অনুপস্থিত হলেও চলতে থাকে, আর কিছু ব্যর্থ হলে non-zero দিয়ে বেরিয়ে যায়। প্রতিটি টুকরো সম্পূর্ণ প্রোগ্রাম হিসেবে দেখানো, তাই পড়ার সাথে সাথে প্রতিটি চালাতে পারেন।

## In this chapter

- [The Project](ch12-01-the-project.md)
- [Reading Input](ch12-02-reading-input.md)
- [Counting and Multiple Files](ch12-03-counting-and-multiple-files.md)
- [Flags and the Complete Tool](ch12-04-flags-and-the-complete-tool.md)
- [Testing the Tool](ch12-05-testing-the-tool.md)

## আরও গভীরে

**বাইট আর অক্ষর এক নয়।** `text.len` UTF-8 বাইট গোনে, তাই `'héllo'` ৬ বাইট কিন্তু ৫ অক্ষর। `len_utf8()` কোড পয়েন্ট গোনে:

```v
fn main() {
	s := 'héllo'
	println(s.len)
	println(s.len_utf8())
}
```
```output
6
5
```

`wc -c` ক্লোনের জন্য বাইটই সঠিক; UI-তে "অক্ষর" মানে `len_utf8()` ব্যবহার করুন। কোনোটিই grapheme cluster গোনে না - স্কিন-টোন মডিফায়ারসহ একটি emoji কয়েকটি কোড পয়েন্ট - এজন্যই `graphemes()` আছে।

**লাইন শেষ।** `split_into_lines()` `\n`, `\r\n` আর `\r` গ্রহণ করে, আর টার্মিনেটর ফেলে দেয়। `fields()` শুধু স্পেস, ট্যাব আর নিউলাইনকে হোয়াইটস্পেস ধরে, তাই পড়ে থাকা `\r` শব্দের সাথে লেগে থাকে। আগেভাগেই স্বাভাবিক করুন।

**বড় ফাইল স্ট্রিম করা।** `os.read_file` পুরো ফাইল মেমোরিতে লোড করে। কয়েক গিগাবাইটের লগে একবারে একটি বাফার পড়ুন:

```v
import os

fn main() {
	path := 'data.txt'
	os.write_file(path, 'abcdefghij') or { panic(err) }
	mut f := os.open(path) or { panic(err) }
	mut total := 0
	mut buf := []u8{len: 4}
	for {
		n := f.read(mut buf) or { break }
		if n == 0 {
			break
		}
		total += n
	}
	f.close()
	println(total)
}
```
```output
10
```

`read` বাফার পূরণ করে আর কত বাইট পড়ল তা ফেরত দেয়; `0` মানে ফাইলের শেষ। একই প্রোগ্রাম পুরো ফাইল না ধরে বাফারে `\n` খুঁজে লাইনও গুনতে পারে।

**লাইন পড়া।** লাইনই একক হলে `os.read_lines` সংক্ষিপ্ত রূপ - এটি লাইন টার্মিনেটর সরায়:

```v
import os

fn main() {
	os.write_file('lines.txt', 'alpha\nbeta\n') or { panic(err) }
	lines := os.read_lines('lines.txt') or { panic(err) }
	println(lines.len)
	println(lines[0])
}
```
```output
2
alpha
```

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `text.split('\n').len` | ফাইল নিউলাইনে শেষ হলে একটি বাড়তি লাইন গোনে | `text.split_into_lines().len` |
| `text.split(' ').len` | বারবার স্পেস, ট্যাব ও নিউলাইনে খালি শব্দ গোনে | `text.fields().len` |
| হ্যান্ডলার ছাড়া `os.read_file(path)` | কম্পাইল এরর: `os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | `or { ... }` বা `!` যোগ করুন |
| `fn main() !` | কম্পাইল এরর: `function main cannot return values` | `main`-এ এরর সামলান, বা লজিক `!` ফেরত দেওয়া helper-এ সরান |
| `exit()`-এর পরে কোড | ওয়ার্নিং: `@[noreturn]` কলের পরে পৌঁছানো যায় না | মুছুন, বা পুনর্গঠন করুন |
| `defer`-এ এরর হ্যান্ডলিং | কম্পাইল এরর: `defer` ব্লকে এরর প্রোপাগেশন অনুমোদিত নয় | সেখানেই এরর সামলান: `os.rm(path) or {}` |
| `_test.v` ফাইল পাশের ফাংশন দেখতে পায় না | `v test` রিপোর্ট করে `unknown function` | দুই ফাইলেই `module main` ঘোষণা করুন, বা কোড নামকরা module-এ সরান |

## রেফারেন্স

| API | সিগনেচার (যেভাবে ব্যবহৃত) | নোট |
|---|---|---|
| `os.args` | `[]string` | `[0]` এক্সিকিউটেবল |
| `os.read_file(path)` | `!string` | পুরো ফাইল মেমোরিতে |
| `os.read_lines(path)` | `![]string` | টার্মিনেটর সরানো |
| `os.write_file(path, text)` | `!` | তৈরি বা ট্রাংকেট করে |
| `os.open(path)` | `!File` | স্ট্রিমিং পড়ার জন্য |
| `os.get_raw_stdin()` | `[]u8` | স্ট্যান্ডার্ড ইনপুট থেকে বাইট |
| `os.input(prompt)` | `string` | ইন্টারঅ্যাকটিভ লাইন |
| `exit(code)` | noreturn | প্রসেসের exit স্ট্যাটাস |
| `eprintln(s)` | - | স্ট্যান্ডার্ড এরর |
| `text.split_into_lines()` | `[]string` | `\n`, `\r\n`, `\r` সামলায় |
| `text.fields()` | `[]string` | যেকোনো হোয়াইটস্পেসে ভাগ করে |
| `text.len` / `text.len_utf8()` | `int` | বাইট / কোড পয়েন্ট |

## অনুশীলনী

1. একটি `-L` ফ্ল্যাগ যোগ করুন যা শুধু সবচেয়ে লম্বা লাইনের দৈর্ঘ্য প্রিন্ট করে,
   `os.read_lines` আর একটি লুপ দিয়ে।
2. `wordcount` মোটের আগে প্রতি ফাইল একটি লাইন প্রিন্ট করুক, যেমন
   `a.txt: 2 5 24`, আর শেষে মোট যোগফল থাকুক।
3. টুলটিকে `--help` ফ্ল্যাগ দিন যা usage প্রিন্ট করে কোড `0` দিয়ে বেরোয়, আর ভুল
   ফ্ল্যাগ কোড `2` দিয়ে বেরোয়।

এরপর, [অধ্যায় 13: ফাংশনাল ফিচার](ch13-functional-features.md) V-এর ফাংশনাল দিকে ফেরে।
