# flagها و ابزار کامل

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

## قدم ۷: ابزار کامل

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
