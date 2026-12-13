# فصل ۱۲: پروژه I/O: ساخت یک ابزار CLI

ابزار خط فرمان کوچک‌ترین شکل مفید یک برنامه واقعی است: آرگومان‌ها را می‌خواند، فایل‌ها را باز می‌کند، خطاها را مدیریت می‌کند، خروجی می‌نویسد و کد خروجی برمی‌گرداند که شل بتواند بر آن عمل کند. این فصل یکی می‌سازد - `wordcount`، یک کلون کوچک از `wc` - و از آن برای تمرین همزمان همه چیز فصل‌های قبل استفاده می‌کند.

ابزار نهایی خطوط، کلمات و کاراکترها را در فایل‌ها یا روی ورودی استاندارد می‌شمارد، فلگ‌های `-l`، `-w` و `-c` را می‌پذیرد، وقتی یک فایل گمشده است ادامه می‌دهد، و وقتی چیزی شکست خورد با کد غیر صفر خارج می‌شود. هر تکه به صورت برنامه کامل نشان داده می‌شود، تا هر کدام را همان‌طور که می‌خوانید اجرا کنید.

## چه چیزی می‌سازیم

```
wordcount/
  v.mod
  main.v
```

برای ابزاری به این اندازه یک فایل کافی است. `main.v` منطق شمارش، تجزیه‌کننده آرگومان و `fn main` را نگه می‌دارد؛ بعداً یک فایل تست کنارش می‌نشیند.

## راه‌اندازی پروژه

`v init` فایل ماژول و یک `main.v` سلام‌دنیا می‌سازد:

```bash
mkdir wordcount
cd wordcount
v init
```

یک `v.mod` با نام پروژه می‌نویسد و یک `main.v` که `Hello World!` چاپ می‌کند. از اینجا به بعد `main.v` را با کد خودمان جایگزین می‌کنیم و با `v run .` اجرایش می‌کنیم.

## مبانی

### قدم ۱: خواندن آرگومان‌ها

`os.args` فهرست آرگومان‌های فرایند است. اندیس `0` خود فایل اجرایی است، پس آرگومان‌های کاربر از `1` شروع می‌شوند:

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

بدون آرگومان اجرا کنید و خط استفاده را می‌گیرید. به صورت `wordcount notes.txt` اجرا کنید و `os.args[1]` همان `notes.txt` است.

### قدم ۲: خواندن یک فایل

`os.read_file` یک `!string` برمی‌گرداند: یا محتوای فایل یا یک خطا. باید result را مدیریت کنید - V از کامپایل فراخوانی‌ای که خطایش نادیده گرفته شده امتناع می‌کند:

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

بلوک `or { ... }` فقط هنگام شکست اجرا می‌شود و `err` مقدار خطا داخل آن است. `panic(err)` برنامه را متوقف و پیام را چاپ می‌کند؛ یک CLI واقعی به جای آن یک خط دوستانه چاپ و خارج می‌شود، که قدم ۵ این کار را می‌کند.

### قدم ۳: شمردن خطوط، کلمات و کاراکترها

نسخه ساده‌لوحانه به دو روش جالب اشتباه است. `split('\n')` برای فایلی که با خط جدید تمام می‌شود یک خط اضافه می‌شمارد، و `split(' ')` هر دنباله دو فاصله را یک کلمه خالی می‌داند:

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

`split_into_lines()` روی پایان‌خط‌ها تقسیم می‌کند و خط خالی آخر نمی‌سازد. `fields()` روی هر دنباله فضای خالی تقسیم می‌کند - فاصله، تب، خط جدید. `len` روی رشته یک فیلد است: تعداد بایت‌ها.

شمارنده‌ها را در یک struct بپیچید تا بقیه برنامه بتواند آن‌ها را به صورت یک مقدار پاس دهد:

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

`replace` پایان‌خط‌های ویندوز را پیش از شمارش نرمال می‌کند. این تزئینی نیست: `split_into_lines()` کاراکتر `\r` را حذف می‌کند، اما `fields()` نه، بنابراین یک فایل CRLF یک `\r` چسبیده به انتهای هر کلمه می‌گذاشت.

### قدم ۴: چند فایل، و خطاهایی که اجرا را متوقف نمی‌کنند

یک حلقه `for` به علاوه `continue` در بلوک `or` رفتار معمول CLI را می‌دهد: فایل بد را گزارش کن، فایل‌های خوب را نگه دار:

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

`exit(1)` انتخاب تولیدی برای خطا بود، اما خارج شدن در میانه فایل‌های باقی‌مانده را رد می‌کرد، بنابراین ابزار شکست را ثبت می‌کند و در انتها خارج می‌شود.

### قدم ۵: stdin و کدهای خروج

بدون آرگومان فایل، یک فیلتر یونیکسی ورودی استاندارد را می‌خواند. `os.get_raw_stdin()` بایت‌های خام را برمی‌گرداند؛ `bytestr()` آن‌ها را به رشته تبدیل می‌کند. بلوک `v no_run` است چون منتظر پایان ورودی می‌ماند - با یک pipe اجرایش کنید، نه تعاملی:

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

ورودی لوله‌شده مثل `echo 'one two' | wordcount` آن را تغذیه می‌کند. توجه کنید `get_raw_stdin` منتظر پایان ورودی می‌ماند - برای pipe ها و تغییر مسیرهاست، نه برای یک پرسش. برای یک سؤال تعاملی، `os.input('name? ')` وجود دارد.

کدهای خروج روش گزارش موفقیت یک CLI به شل است. `exit(0)` یعنی موفقیت، هر مقدار غیر صفر یعنی شکست، و شل عدد را می‌بیند: `exit(3)` در یک برنامه V باعث `$LASTEXITCODE` (در PowerShell) یا `$?` (در sh) برابر ۳ می‌شود. کد بعد از `exit` غیرقابل دسترسی است و کامپایلر درباره‌اش هشدار می‌دهد.

### قدم ۶: فلگ‌ها

ابزارهای واقعی علاوه بر مسیرها، گزینه‌ها را هم می‌خوانند. یک `match` روی هر آرگومان برای ابزار کوچک کافی است:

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

کتابخانه استاندارد ماژول `flag` را هم برای تجزیه‌کننده‌های به سبک GNU دارد؛ وقتی فهرست گزینه‌ها از چند مورد بیشتر شد ارزش استفاده دارد.

### قدم ۷: ابزار کامل

کنار هم گذاشتن تکه‌ها - آرگومان‌ها، فایل‌ها یا stdin، گزارش خطا و یک کد خروج:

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

این بلوک `v no_run` علامت خورده چون وقتی بدون آرگومان شروع شود stdin را می‌خواند - اجرای آن در مهارکننده تست تا ابد منتظر ورودی می‌ماند. هنوز توسط CI کامپایل می‌شود و می‌توانید خودتان اجرایش کنید:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` به خطای استاندارد می‌نویسد، بنابراین خطوط خطا هرگز با شمارش‌ها روی خروجی استاندارد مخلوط نمی‌شوند - شمارش‌ها قابل pipe می‌مانند.

## تست کردن کد شمارش

`assert` برای یک تابع کوچک کل فریم‌ورک تست است:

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

در یک پروژه، هر تابع `test_` در فایلی `_test.v` زندگی می‌کند و `v test .` آن‌ها را اجرا می‌کند:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

دو جزئیات اینجا مهم است. فایل تست باید `module main` را اعلان کند تا توابع فایل‌های همسایه را در این نسخه V ببیند - بدون اعلان `v test .` گزارش می‌دهد `unknown function: word_count`. و فایل تست `fn main` ندارد؛ `v test` اجراکننده را تأمین می‌کند.

```bash
v test .
```

## عمیق‌تر

**بایت‌ها کاراکتر نیستند.** `text.len` بایت‌های UTF-8 را می‌شمارد، بنابراین `'héllo'` شش بایت اما پنج کاراکتر است. `len_utf8()` نقطه‌های کد را می‌شمارد:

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

برای کلون `wc -c` بایت‌ها درست‌اند؛ برای «کاراکترها» در یک UI از `len_utf8()` استفاده کنید. هیچ‌کدام خوشه‌های گرافمی را نمی‌شمارند - یک ایموجی با اصلاح‌کننده رنگ پوست چند نقطه کد است - به همین دلیل `graphemes()` وجود دارد.

**پایان‌خط‌ها.** `split_into_lines()` ورودی‌های `\n`، `\r\n` و `\r` را می‌پذیرد و پایان‌دهنده را حذف می‌کند. `fields()` فقط فاصله، تب و خط جدید را فضای خالی می‌داند، بنابراین یک `\r` سرگردان به کلمه می‌چسبد. زود نرمال کنید.

**جریان دادن یک فایل بزرگ.** `os.read_file` کل فایل را در حافظه بار می‌کند. برای یک لاگ چند گیگابایتی، بافر به بافر بخوانید:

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

`read` بافر را پر می‌کند و تعداد بایت‌های خوانده‌شده را برمی‌گرداند؛ `0` یعنی پایان فایل. همان برنامه می‌تواند با پیمایش بافر برای `\n` خطوط را بشمارد، بدون اینکه هرگز کل فایل را نگه دارد.

**خواندن خطوط.** وقتی خط واحد است، `os.read_lines` شکل کوتاه است - پایان‌دهنده‌های خط را حذف می‌کند:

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

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `text.split('\n').len` | وقتی فایل با خط جدید تمام می‌شود یک خط اضافه می‌شمارد | `text.split_into_lines().len` |
| `text.split(' ').len` | برای فاصله‌های تکراری، تب‌ها و خطوط جدید کلمات خالی می‌شمارد | `text.fields().len` |
| `os.read_file(path)` بدون مدیریت‌کننده | خطای کامپایل: `os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | `or { ... }` یا `!` اضافه کنید |
| `fn main() !` | خطای کامپایل: `function main cannot return values` | خطاها را در `main` مدیریت کنید، یا منطق را به تابع کمکی که `!` برمی‌گرداند ببرید |
| کد بعد از `exit()` | هشدار: کد غیرقابل دسترسی بعد از فراخوانی `@[noreturn]` | حذفش کنید، یا بازساختار دهید |
| مدیریت خطا در `defer` | خطای کامپایل: انتشار خطا داخل بلوک‌های `defer` مجاز نیست | خطا را همان‌جا مدیریت کنید: `os.rm(path) or {}` |
| فایل `_test.v` تابع همسایه را نمی‌بیند | `v test` گزارش می‌دهد `unknown function` | در هر دو فایل `module main` اعلان کنید، یا کد را به ماژول نام‌دار ببرید |

## مرجع

| API | امضا (به شکلی که استفاده شد) | یادداشت |
|---|---|---|
| `os.args` | `[]string` | `[0]` همان فایل اجرایی است |
| `os.read_file(path)` | `!string` | کل فایل در حافظه |
| `os.read_lines(path)` | `![]string` | پایان‌دهنده‌ها حذف شده |
| `os.write_file(path, text)` | `!` | می‌سازد یا کوتاه می‌کند |
| `os.open(path)` | `!File` | برای خواندن جریانی |
| `os.get_raw_stdin()` | `[]u8` | بایت‌ها از ورودی استاندارد |
| `os.input(prompt)` | `string` | خط تعاملی |
| `exit(code)` | noreturn | وضعیت خروج فرایند |
| `eprintln(s)` | - | خطای استاندارد |
| `text.split_into_lines()` | `[]string` | `\n`، `\r\n`، `\r` را مدیریت می‌کند |
| `text.fields()` | `[]string` | روی هر فضای خالی تقسیم می‌کند |
| `text.len` / `text.len_utf8()` | `int` | بایت / نقطه‌های کد |

## تمرین‌ها

1. یک فلگ `-L` اضافه کنید که فقط طول بلندترین خط را با `os.read_lines` و یک حلقه چاپ کند.
2. `wordcount` را طوری کنید که خطی برای هر فایل پیش از جمع کل چاپ کند، مثل `a.txt: 2 5 24`، و جمع کل را در انتها نگه دارد.
3. به ابزار یک فلگ `--help` بدهید که استفاده را چاپ و با کد `0` خارج شود، و فلگ اشتباه را با کد `2` خارج کنید.

بعد، [فصل ۱۳: ویژگی‌های تابعی](ch13-functional-features.md) به سمت تابعی V می‌پردازد.
