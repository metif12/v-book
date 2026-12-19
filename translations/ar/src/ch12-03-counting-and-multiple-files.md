# Counting and Multiple Files

النسخة الساذجة خاطئة بطريقتين مثيرتين. `split('\n')` يعدّ سطراً
إضافياً لملف ينتهي بسطر جديد، و`split(' ')` يعامل كل
تتابع من مسافتين ككلمة فارغة:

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

`split_into_lines()` يقسّم على نهايات الأسطر ولا يبتكر سطراً أخيراً
فارغاً. `fields()` يقسّم على أي تتابع من المسافات البيضاء - المسافات وعلامات الجدولة والأسطر الجديدة.
`len` على نص حقل: عدد البايتات.

غلّف العدادات في struct حتى يستطيع بقية البرنامج تمريرها
كقيمة واحدة:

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

`replace` يطبّع نهايات أسطر Windows قبل العدّ. الأمر ليس تجميلياً:
`split_into_lines()` يزيل `\r`، لكن `fields()` لا يفعل، فملف
CRLF يترك `\r` ملتصقاً بنهاية كل كلمة.

## الخطوة 4: ملفات كثيرة، وأخطاء لا توقف التشغيل

حلقة `for` مع `continue` في بلوك `or` تعطي سلوك CLI المعتاد:
أبلغ عن الملف السيئ، وأبقِ الجيدة:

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

`exit(1)` سيكون الخيار الإنتاجي للخطأ، لكن الخروج في
المنتصف سيتخطى الملفات المتبقية، لذا تسجّل الأداة الفشل وتخرج في النهاية.

## الخطوة 5: المدخل القياسي ورموز الخروج

بلا وسائط ملفات، يقرأ مرشّح Unix المدخل القياسي.
`os.get_raw_stdin()` يعيد البايتات الخام؛ و`bytestr()` يحولها إلى
نص. البلوك `v no_run` لأنه ينتظر انتهاء المدخل - شغّله
بأنبوب (pipe)، لا تفاعلياً:

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

المدخل المُوجَّه بأنبوب مثل `echo 'one two' | wordcount` يغذّيه. لاحظ أن
`get_raw_stdin` ينتظر انتهاء المدخل - إنه مخصص للأنابيب وإعادة التوجيه،
لا لسؤال تفاعلي. لسؤال تفاعلي، توجد `os.input('name? ')`
بدلاً من ذلك.

رموز الخروج هي كيف تبلّغ أداة CLI الصدفة بالنجاح. `exit(0)` تعني
نجاحاً، وأي قيمة غير صفرية تعني فشلاً، والصدفة ترى الرقم:
`exit(3)` في برنامج V يجعل `$LASTEXITCODE` (PowerShell) أو `$?` (sh) يساوي 3.
الكود بعد `exit` غير قابل للوصول، ويحذّر منه المصرِّف.
