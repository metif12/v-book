# Flags and the Complete Tool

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

## مرحلہ 7: مکمل ٹول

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
