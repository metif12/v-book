# Counting and Multiple Files

سادہ ورژن دو دلچسپ طریقوں سے غلط ہے۔ `split('\n')` اس فائل کے لیے ایک
اضافی لائن گنتا ہے جو نئی لائن پر ختم ہو، اور `split(' ')` دو اسپیسز کے ہر جوڑے کو خالی لفظ سمجھتا ہے:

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

`split_into_lines()` لائن کے اختتام پر تقسیم کرتا ہے اور کوئی خالی آخری
لائن نہیں بناتا۔ `fields()` وائٹ اسپیس کے کسی بھی سلسلے پر تقسیم کرتا ہے — اسپیسز، ٹیبز، نئی لائنیں۔
اسٹرنگ پر `len` ایک فیلڈ ہے: بائٹس کی تعداد۔

کاؤنٹرز کو struct میں لپیٹیں تاکہ باقی پروگرام انہیں ایک قدر کے طور پر
منتقل کر سکے:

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

`replace` گننے سے پہلے ونڈوز کے لائن اینڈنگز کو نارمل کرتا ہے۔ یہ ظاہری نہیں:
`split_into_lines()` `\r` کو ہٹا دیتا ہے، لیکن `fields()` نہیں، اس لیے CRLF فائل
ہر لفظ کے آخر میں ایک `\r` چپکا رہنے دیتی۔

## مرحلہ 4: کئی فائلیں، اور ایسی خرابیاں جو رن نہ روکیں

`for` لوپ اور `or` بلاک میں `continue` عام CLI سلوک دیتے ہیں:
خراب فائل بتائیں، اچھی جاری رکھیں:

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

`exit(1)` خرابی کے لیے پروڈکشن کا انتخاب ہوتا، لیکن بیچ میں ختم ہونا
باقی فائلیں چھوڑ دیتا، اس لیے ٹول ناکامی ریکارڈ کرتا ہے اور آخر میں ختم ہوتا ہے۔

## مرحلہ 5: stdin اور ایگزٹ کوڈز

فائل دلیلوں کے بغیر یونکس فلٹر معیاری ان پٹ پڑھتا ہے۔
`os.get_raw_stdin()` خام بائٹس واپس کرتا ہے؛ `bytestr()` انہیں اسٹرنگ میں بدلتا ہے۔
یہ بلاک `v no_run` ہے کیونکہ یہ ان پٹ کے ختم ہونے کا انتظار کرتا ہے - اسے
پائپ کے ساتھ چلائیں، انٹرایکٹو نہیں:

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

`echo 'one two' | wordcount` جیسا پائپ شدہ ان پٹ اسے کھلاتا ہے۔ نوٹ کریں کہ
`get_raw_stdin` ان پٹ کے ختم ہونے کا انتظار کرتا ہے — یہ پائپس اور
ری ڈائریکٹس کے لیے ہے، کسی پرامپٹ کے لیے نہیں۔ انٹرایکٹو سوال کے لیے `os.input('name? ')`
موجود ہے۔

ایگزٹ کوڈز وہ طریقہ ہیں جس سے CLI شیل کو کامیابی بتاتا ہے۔ `exit(0)` یعنی
کامیابی، کوئی بھی غیر صفر قدر یعنی ناکامی، اور شیل وہ عدد دیکھتا ہے:
V پروگرام میں `exit(3)`، `$LASTEXITCODE` (PowerShell) یا `$?` (sh) کو 3 بنا دیتا ہے۔
`exit` کے بعد کا کوڈ ناقابلِ رسائی ہے، اور کمپائلر اس پر وارننگ دیتا ہے۔
