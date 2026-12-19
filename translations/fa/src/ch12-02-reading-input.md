# خواندن ورودی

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
