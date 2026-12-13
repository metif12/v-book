# অধ্যায় 12: I/O প্রজেক্ট: CLI টুল তৈরি

কমান্ড-লাইন টুল আসল প্রোগ্রামের সবচেয়ে ছোট কাজের আকৃতি: এটি আর্গুমেন্ট পড়ে, ফাইল খোলে, এরর সামলায়, আউটপুট লেখে, আর এমন এক্সিট কোড ফেরত দেয় যা শেল কাজে লাগাতে পারে। এই অধ্যায়ে একটি বানানো হবে - `wordcount`, `wc`-এর ছোট ক্লোন - আর এটি দিয়ে আগের অধ্যায়ের সবকিছু একসাথে অভ্যাস করা হবে।

শেষ হওয়া টুলটি ফাইল বা স্ট্যান্ডার্ড ইনপুটে লাইন, শব্দ আর অক্ষর গোনে, `-l`, `-w` আর `-c` ফ্ল্যাগ নেয়, একটি ফাইল অনুপস্থিত হলেও চলতে থাকে, আর কিছু ব্যর্থ হলে non-zero দিয়ে বেরিয়ে যায়। প্রতিটি টুকরো সম্পূর্ণ প্রোগ্রাম হিসেবে দেখানো, তাই পড়ার সাথে সাথে প্রতিটি চালাতে পারেন।

## আমরা যা বানাচ্ছি

```
wordcount/
  v.mod
  main.v
```

এই আকারের টুলের জন্য এক ফাইলই যথেষ্ট। `main.v`-এ থাকবে গোনার লজিক, আর্গুমেন্ট পার্সার আর `fn main`; পরে তার পাশে একটি টেস্ট ফাইল বসবে।

## প্রজেক্ট সেটআপ

`v init` module ফাইল আর hello-world `main.v` তৈরি করে:

```bash
mkdir wordcount
cd wordcount
v init
```

এটি প্রজেক্টের নামসহ `v.mod` লেখে, আর একটি `main.v` যা `Hello World!` প্রিন্ট করে। এখান থেকে `main.v`-কে নিজের কোড দিয়ে বদলে `v run .` দিয়ে চালাব।

## মূল বিষয়

### ধাপ ১: আর্গুমেন্ট পড়া

`os.args` প্রসেসের আর্গুমেন্ট তালিকা। ইনডেক্স `0` হল এক্সিকিউটেবল নিজে, তাই ব্যবহারকারীর আর্গুমেন্ট শুরু হয় `1` থেকে:

```v
import os

fn main() {
	if os.args.len < 2 {
		println('usage: wordcount <file>')
		return
	}
	println('counting ${os.args[1]}')
}
```
```output
usage: wordcount <file>
```

আর্গুমেন্ট ছাড়া চালালে usage লাইন পাবেন। `wordcount notes.txt` হিসেবে চালালে `os.args[1]` হল `notes.txt`।

### ধাপ ২: একটি ফাইল পড়া

`os.read_file` একটি `!string` ফেরত দেয়: হয় ফাইলের বিষয়বস্তু নয়তো এরর। Result সামলাতেই হবে - এরর উপেক্ষা করা কল V কম্পাইল করতে অস্বীকার করে:

```v
import os

fn main() {
	path := 'sample.txt'
	os.write_file(path, 'the quick brown fox\njumps over the lazy dog\n') or { panic(err) }
	text := os.read_file(path) or { panic(err) }
	println(text)
}
```
```output
the quick brown fox
jumps over the lazy dog
```

`or { ... }` ব্লক শুধু ব্যর্থতায় চলে, আর এর ভিতরে `err` হল এরর মান। `panic(err)` প্রোগ্রাম থামিয়ে বার্তা প্রিন্ট করে; আসল CLI বদলে বন্ধুত্বপূর্ণ একটি লাইন প্রিন্ট করে বেরিয়ে যায়, যা ধাপ ৫ করে।

### ধাপ ৩: লাইন, শব্দ আর অক্ষর গোনা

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

### ধাপ ৪: অনেক ফাইল, আর যে এরর রান থামায় না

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

### ধাপ ৫: stdin আর exit কোড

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

### ধাপ ৬: ফ্ল্যাগ

আসল টুল পাথের পাশাপাশি option-ও পড়ে। ছোট টুলের জন্য প্রতিটি আর্গুমেন্টের উপর একটি `match` যথেষ্ট:

```v
struct Options {
mut:
	lines bool
	words bool
	chars bool
	files []string
}

fn parse(args []string) Options {
	mut o := Options{}
	for a in args {
		match a {
			'-l' { o.lines = true }
			'-w' { o.words = true }
			'-c' { o.chars = true }
			else { o.files << a }
		}
	}
	return o
}

fn main() {
	o := parse(['-l', 'a.txt', '-c'])
	println('${o.lines} ${o.words} ${o.chars} ${o.files}')
}
```
```output
true false true ['a.txt']
```

স্ট্যান্ডার্ড লাইব্রেরিতে GNU-ধাঁচের পার্সারের জন্য `flag` module-ও আছে; option তালিকা এক মুঠোর বেশি বড় হলে এটি ব্যবহার করা ভালো।

### ধাপ ৭: সম্পূর্ণ টুল

টুকরোগুলো একসাথে জোড়া লাগিয়ে - আর্গুমেন্ট, ফাইল বা stdin, এরর রিপোর্টিং আর একটি exit কোড:

```v no_run
import os

struct Stats {
mut:
	lines int
	words int
	chars int
}

fn (mut s Stats) add(text string) {
	normalized := text.replace('\r\n', '\n')
	s.lines += normalized.split_into_lines().len
	s.words += normalized.fields().len
	s.chars += text.len
}

fn count_file(path string, mut total Stats) ! {
	text := os.read_file(path)!
	total.add(text)
}

fn main() {
	paths := os.args[1..]
	mut total := Stats{}
	if paths.len == 0 {
		total.add(os.get_raw_stdin().bytestr())
	} else {
		mut failed := false
		for path in paths {
			count_file(path, mut total) or {
				eprintln('wordcount: ${err}')
				failed = true
				continue
			}
		}
		if failed {
			exit(1)
		}
	}
	println('${total.lines} ${total.words} ${total.chars}')
}
```

এই ব্লকটি `v no_run` কারণ আর্গুমেন্ট ছাড়া শুরু করলে এটি stdin পড়ে - টেস্ট হারনেসে চালালে ইনপুটের জন্য অনন্তকাল অপেক্ষা করত। CI তবুও এটিকে কম্পাইল করে, আর আপনি নিজে চালাতে পারেন:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` স্ট্যান্ডার্ড এররে লেখে, তাই এররের লাইন কখনো স্ট্যান্ডার্ড আউটপুটের সংখ্যাগুলোর সাথে মেশে না - সংখ্যাগুলো পাইপযোগ্য থাকে।

## গোনার কোড টেস্ট করা

ছোট ফাংশনের জন্য `assert`-ই পুরো টেস্টিং ফ্রেমওয়ার্ক:

```v
fn word_count(text string) int {
	return text.fields().len
}

fn main() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
	println('assertions passed')
}
```
```output
assertions passed
```

প্রজেক্টে প্রতিটি `test_` ফাংশন থাকে `_test.v` ফাইলে আর `v test .` সেগুলো চালায়:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

এখানে দুটি খুঁটিনাটি গুরুত্বপূর্ণ। এই V সংস্করণে পাশের ফাইলের ফাংশন দেখতে টেস্ট ফাইলকে `module main` ঘোষণা করতে হবে - ঘোষণা ছাড়া `v test .` রিপোর্ট করে `unknown function: word_count`। আর টেস্ট ফাইলে `fn main` থাকে না; রানার জোগায় `v test`।

```bash
v test .
```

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
