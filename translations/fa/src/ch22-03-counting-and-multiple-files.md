# شمارش و چند فایل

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

## قدم ۴: چند فایل، و خطاهایی که اجرا را متوقف نمی‌کنند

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

## قدم ۵: stdin و کدهای خروج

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
