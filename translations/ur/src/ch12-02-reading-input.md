# Reading Input

### مرحلہ 1: دلیلیں پڑھیں

`os.args` پروسیس کی دلیل فہرست ہے۔ انڈیکس `0` خود ایگزیکیوٹیبل ہے،
اس لیے صارف کی دلیلیں `1` سے شروع ہوتی ہیں:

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

بغیر دلیلوں کے چلائیں تو usage لائن ملتی ہے۔
`wordcount notes.txt` کے طور پر چلائیں اور `os.args[1]` یعنی `notes.txt`۔

### مرحلہ 2: فائل پڑھیں

`os.read_file` ایک `!string` واپس کرتا ہے: یا فائل کے مندرجات یا ایک خرابی۔
آپ کو رزلٹ سنبھالنا ہوگا - V ایسی کال کمپائل نہیں کرتا جس کی خرابی نظر انداز ہو:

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

`or { ... }` بلاک صرف ناکامی پر چلتا ہے، اور اس کے اندر `err` خرابی کی قدر ہے۔
`panic(err)` پروگرام روک کر پیغام پرنٹ کرتا ہے؛ ایک حقیقی CLI اس کے بجائے
دوستانہ سطر پرنٹ کر کے ختم ہوتا ہے، جو مرحلہ 5 کرتا ہے۔
