# باب ۱۲: I/O پروجیکٹ: CLI ٹول بنانا

کمانڈ لائن ٹول ایک حقیقی پروگرام کی سب سے چھوٹی مفید شکل ہے: یہ
دلیلیں پڑھتا ہے، فائلیں کھولتا ہے، خرابیاں سنبھالتا ہے، آؤٹ پٹ لکھتا ہے، اور ایسا ایگزٹ
کوڈ واپس کرتا ہے جس پر شیل عمل کر سکے۔ یہ باب ایسا ایک ٹول بناتا ہے — `wordcount`،
`wc` کا ایک چھوٹا سا نقل — اور اسے پچھلے ابواب کی ہر چیز ایک ساتھ مشق کرنے کے لیے استعمال کرتا ہے۔

مکمل ٹول فائلوں یا معیاری ان پٹ میں لکیریں، الفاظ اور حروف گنتا ہے،
`-l`، `-w` اور `-c` فلیگز قبول کرتا ہے، ایک فائل غائب ہونے پر بھی جاری رہتا ہے، اور
جب کچھ ناکام ہو تو غیر صفر کے ساتھ ختم ہوتا ہے۔ ہر حصہ مکمل پروگرام کے طور پر دکھایا گیا ہے،
اس لیے آپ پڑھتے ہوئے ہر ایک چلا سکتے ہیں۔

## ہم کیا بنا رہے ہیں

```
wordcount/
  v.mod
  main.v
```

اس سائز کے ٹول کے لیے ایک فائل کافی ہے۔ `main.v` میں گنتی کی منطق،
دلیل پارسر اور `fn main` ہے؛ بعد میں اس کے ساتھ ایک ٹیسٹ فائل آتی ہے۔

## پروجیکٹ سیٹ اپ

`v init` ماڈیول فائل اور ایک hello-world `main.v` بناتا ہے:

```bash
mkdir wordcount
cd wordcount
v init
```

یہ پروجیکٹ کے نام والا `v.mod`، اور ایک `main.v` لکھتا ہے جو
`Hello World!` پرنٹ کرتا ہے۔ اب سے ہم `main.v` کو اپنے کوڈ سے بدلیں گے اور اسے
`v run .` سے چلائیں گے۔

## بنیادی باتیں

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

### مرحلہ 3: لکیریں، الفاظ اور حروف گنیں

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

### مرحلہ 4: کئی فائلیں، اور ایسی خرابیاں جو رن نہ روکیں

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

### مرحلہ 5: stdin اور ایگزٹ کوڈز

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

### مرحلہ 6: فلیگز

حقیقی ٹولز راستوں کے علاوہ آپشنز بھی پڑھتے ہیں۔ ہر دلیل پر ایک `match`
چھوٹے ٹول کے لیے کافی ہے:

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

معیاری لائبریری میں GNU انداز پارسرز کے لیے `flag` ماڈیول بھی آتا ہے؛ جب آپشن
کی فہرست مٹھی بھر سے بڑھ جائے تو یہ استعمال کرنا مناسب ہے۔

### مرحلہ 7: مکمل ٹول

ٹکڑوں کو جوڑ کر - دلیلیں، فائلیں یا stdin، خرابی کی رپورٹنگ اور
ایک ایگزٹ کوڈ:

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

یہ بلاک `v no_run` نشان زد ہے کیونکہ بغیر دلیلوں کے چلنے پر یہ stdin پڑھتا ہے -
ٹیسٹ ہارنیس میں چلانا ان پٹ کا ہمیشہ انتظار کرتا رہے گا۔ CI پھر بھی اسے کمپائل کرتا ہے،
اور آپ خود بھی چلا سکتے ہیں:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` معیاری خرابی پر لکھتا ہے، اس لیے خرابی کی لکیریں معیاری آؤٹ پٹ کے گنتی والے اعداد سے کبھی نہیں ملتے -
گنتی پائپ کے قابل رہتی ہے۔

## گنتی کے کوڈ کی جانچ

چھوٹے فنکشن کے لیے `assert` ہی پورا ٹیسٹ فریم ورک ہے:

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

پروجیکٹ میں ہر `test_` فنکشن ایک `_test.v` فائل میں رہتا ہے اور `v test .`
انہیں چلاتا ہے:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

یہاں دو تفصیلیں اہم ہیں۔ ٹیسٹ فائل کو `module main` اعلان کرنا ہوتا ہے تاکہ یہ اس V ورژن میں
ساتھ والی فائلوں کے فنکشنز دیکھ سکے - اعلان کے بغیر
`v test .` کہتا ہے `unknown function: word_count`۔ اور ٹیسٹ فائل میں کوئی
`fn main` نہیں ہوتا؛ `v test` رنر مہیا کرتا ہے۔

```bash
v test .
```

## گہرا جائزہ

**بائٹس حروف نہیں ہیں۔** `text.len` UTF-8 بائٹس گنتا ہے، اس لیے `'héllo'` 6 بائٹس مگر 5 حروف ہے۔
`len_utf8()` کوڈ پوائنٹس گنتا ہے:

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

`wc -c` کے نقل کے لیے بائٹس درست ہیں؛ UI میں "حروف" کے لیے `len_utf8()` استعمال کریں۔
دونوں میں سے کوئی گرافیم کلسٹرز نہیں گنتا - اسکن ٹون موڈیفائر والا ایموجی کئی کوڈ پوائنٹس ہے -
اسی لیے `graphemes()` موجود ہے۔

**لائن اینڈنگز۔** `split_into_lines()` `\n`، `\r\n` اور `\r` قبول کرتا ہے، اور
ٹرمینیٹر گرا دیتا ہے۔ `fields()` صرف اسپیس، ٹیب اور نئی لائن کو
وائٹ اسپیس سمجھتا ہے، اس لیے کوئی بھولا ہوا `\r` لفظ سے چپکا رہ جاتا ہے۔ جلدی نارمل کریں۔

**بڑی فائل کو اسٹریم کرنا۔** `os.read_file` پوری فائل میموری میں لاد دیتا ہے۔
کئی گیگا بائٹ لاگ کے لیے، ایک وقت میں ایک بفر پڑھیں:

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

`read` بفر بھرتا ہے اور بتاتا ہے کہ کتنے بائٹس پڑھے؛ `0` یعنی فائل کا اختتام۔
یہی پروگرام پوری فائل کبھی رکھے بغیر، بفر میں `\n` ڈھونڈ کر لکیریں گن سکتا ہے۔

**لکیریں پڑھنا۔** جب لائن ہی اکائی ہو، `os.read_lines` مختصر شکل ہے -
یہ لائن ٹرمینیٹرز ہٹا دیتا ہے:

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

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `text.split('\n').len` | فائل نئی لائن پر ختم ہو تو ایک اضافی لائن گنتا ہے | `text.split_into_lines().len` |
| `text.split(' ').len` | بار بار اسپیسز، ٹیبز اور نئی لائنوں کے لیے خالی الفاظ گنتا ہے | `text.fields().len` |
| بغیر ہینڈلر `os.read_file(path)` | کمپائل خرابی: `os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | `or { ... }` یا `!` شامل کریں |
| `fn main() !` | کمپائل خرابی: `function main cannot return values` | خرابیاں `main` کے اندر سنبھالیں، یا منطق کسی `!` واپس کرنے والے مددگار میں لے جائیں |
| `exit()` کے بعد کوڈ | وارننگ: `@[noreturn]` کال کے بعد ناقابلِ رسائی کوڈ | اسے حذف کریں، یا دوبارہ ترتیب دیں |
| `defer` میں خرابی کی عاملہ کاری | کمپائل خرابی: `defer` بلاکس کے اندر خرابی آگے بھیجنا منع ہے | وہاں خرابی سنبھالیں: `os.rm(path) or {}` |
| `_test.v` فائل ساتھ والا فنکشن نہیں دیکھ سکتی | `v test` کہتا ہے `unknown function` | دونوں فائلوں میں `module main` اعلان کریں، یا کوڈ کو نام والے ماڈیول میں لے جائیں |

## حوالہ

| API | سگنیچر (جیسا استعمال ہوا) | نوٹس |
|---|---|---|
| `os.args` | `[]string` | `[0]` ایگزیکیوٹیبل ہے |
| `os.read_file(path)` | `!string` | پوری فائل میموری میں |
| `os.read_lines(path)` | `![]string` | ٹرمینیٹرز ہٹے ہوئے |
| `os.write_file(path, text)` | `!` | بناتا یا کاٹتا ہے |
| `os.open(path)` | `!File` | اسٹریمنگ ریڈز کے لیے |
| `os.get_raw_stdin()` | `[]u8` | معیاری ان پٹ سے بائٹس |
| `os.input(prompt)` | `string` | انٹرایکٹو لائن |
| `exit(code)` | noreturn | پروسیس کا ایگزٹ اسٹیٹس |
| `eprintln(s)` | - | معیاری خرابی |
| `text.split_into_lines()` | `[]string` | `\n`، `\r\n`، `\r` سنبھالتا ہے |
| `text.fields()` | `[]string` | کسی بھی وائٹ اسپیس پر تقسیم |
| `text.len` / `text.len_utf8()` | `int` | بائٹس / کوڈ پوائنٹس |

## مشقیں

1. ایک `-L` فلیگ شامل کریں جو صرف سب سے لمبی لائن کی لمبائی پرنٹ کرے،
   `os.read_lines` اور ایک لوپ استعمال کرتے ہوئے۔
2. `wordcount` کو کل سے پہلے فی فائل لائن پرنٹ کرائیں، جیسے
   `a.txt: 2 5 24`، اور کل میزان آخر میں رکھیں۔
3. ٹول کو `--help` فلیگ دیں جو usage پرنٹ کر کے کوڈ
   `0` کے ساتھ ختم ہو، اور غلط فلیگ کو کوڈ `2` کے ساتھ ختم کرائیں۔

آگے، [باب ۱۳: فنکشنل خصوصیات](ch13-functional-features.md) V کے فنکشنل پہلو کی طرف مڑتا ہے۔
