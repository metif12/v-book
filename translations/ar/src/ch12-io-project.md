# الفصل 12: مشروع الإدخال/الإخراج: بناء أداة CLI

أداة سطر الأوامر أصغر شكل مفيد لبرنامج حقيقي: تقرأ
الوسائط، وتفتح الملفات، وتعالج الأخطاء، وتكتب المخرجات، وتعيد رمز خروج
تستطيع الصدفة التصرف بناءً عليه. يبني هذا الفصل واحدة - `wordcount`، نسخة
صغيرة من `wc` - ويستخدمها لتمرين كل شيء من الفصول السابقة
دفعة واحدة.

الأداة النهائية تعدّ الأسطر والكلمات والحروف في الملفات أو على المدخل
القياسي، وتقبل أعلام `-l` و `-w` و `-c`، وتستمر عندما يكون ملف
واحد غائباً، وتخرج برمز غير صفري عندما يفشل شيء. كل قطعة تُعرض
كبرنامج كامل، فيمكنك تشغيل كل واحدة أثناء القراءة.

## ما نبنيه

```
wordcount/
  v.mod
  main.v
```

ملف واحد يكفي لأداة بهذا الحجم. `main.v` يحمل منطق العدّ،
ومحلل الوسائط و`fn main`؛ وملف اختبار يجلس بجانبه لاحقاً.

## إعداد المشروع

`v init` ينشئ ملف الوحدة و`main.v` مرحباً بالعالم:

```bash
mkdir wordcount
cd wordcount
v init
```

يكتب `v.mod` باسم المشروع، و`main.v` يطبع
`Hello World!`. من هنا نستبدل `main.v` بكودنا ونشغّله
بـ `v run .`.

## الأساسيات

### الخطوة 1: قراءة الوسائط

`os.args` قائمة وسائط العملية. الفهرس `0` هو الملف التنفيذي نفسه،
فتبدأ وسائط المستخدم من `1`:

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

شغّله بلا وسائط فتحصل على سطر الاستخدام. شغّله كـ
`wordcount notes.txt` فيكون `os.args[1]` هو `notes.txt`.

### الخطوة 2: قراءة ملف

`os.read_file` يعيد `!string`: إما محتوى الملف أو خطأً.
عليك معالجة النتيجة - فـ V ترفض تصريف استدعاء يُتجاهل خطؤه:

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

بلوك `or { ... }` يعمل فقط عند الفشل، و`err` قيمة الخطأ
داخله. `panic(err)` يوقف البرنامج ويطبع الرسالة؛ أما أداة CLI حقيقية
فتطبع سطراً ودياً وتخرج بدلاً من ذلك، وهذا ما تفعله الخطوة 5.

### الخطوة 3: عدّ الأسطر والكلمات والحروف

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

### الخطوة 4: ملفات كثيرة، وأخطاء لا توقف التشغيل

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

### الخطوة 5: المدخل القياسي ورموز الخروج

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

### الخطوة 6: الأعلام

الأدوات الحقيقية تقرأ الخيارات والمسارات. `match` على كل وسيط
يكفي لأداة صغيرة:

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

المكتبة القياسية تتضمن أيضاً وحدة `flag` لمحللات بأسلوب GNU؛ تستحق
الاستخدام عندما تتجاوز قائمة الخيارات حفنة.

### الخطوة 7: الأداة الكاملة

بجمع القطع - الوسائط، أو الملفات أو المدخل القياسي، والإبلاغ عن الأخطاء
ورمج الخروج:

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

هذا البلوك معلّم `v no_run` لأنه يقرأ المدخل القياسي عند التشغيل بلا
وسائط - تشغيله في منصة اختبار سينتظر المدخل إلى الأبد. ما زال يُصرَّف
في CI، ويمكنك تشغيله بنفسك:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` يكتب إلى الخطأ القياسي، فلا تختلط أسطر الأخطاء بالعدادات
على المخرجات القياسية - وتبقى العدادات قابلة للتوجيه عبر الأنابيب.

## اختبار كود العدّ

`assert` هو إطار الاختبار كله لدالة صغيرة:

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

في مشروع، كل دالة `test_` تعيش في ملف `_test.v` ويشغّلها `v test .`:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

تفصيلان يهمان هنا. يجب أن يعلن ملف الاختبار `module main` ليرى
الدوال من الملفات الشقيقة في هذا الإصدار من V - وبدون التعريف
يبلّغ `v test .` عن `unknown function: word_count`. وملف الاختبار لا يحتوي
`fn main`؛ فـ `v test` يوفّر المشغّل.

```bash
v test .
```

## التعمق أكثر

**البايتات ليست حروفاً.** `text.len` يعدّ بايتات UTF-8، فـ `'héllo'` تساوي
6 بايتات لكن 5 حروف. `len_utf8()` يعدّ نقاط الترميز:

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

لنسخة `wc -c` البايتات صحيحة؛ أما "الحروف" في واجهة، فاستخدم
`len_utf8()`. لا هذا ولا ذاك يعدّ عناقيد الـ grapheme - فالإيموجي ببرنامج تعديل لون البشرة عدة نقاط ترميز - ولهذا توجد `graphemes()`.

**نهايات الأسطر.** `split_into_lines()` يقبل `\n` و `\r\n` و `\r`، و
يحذف النهاية. `fields()` يعامل المسافة وعلامة الجدولة والسطر الجديد فقط كمسافات
بيضاء، فيبقى `\r` شارداً ملتصقاً بكلمة. طبّع مبكراً.

**بث ملف كبير.** `os.read_file` يحمّل الملف كله في الذاكرة.
لسجل بحجم عدة غيغابايت، اقرأ مخزناً في كل مرة:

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

`read` يملأ المخزن ويعيد عدد البايتات التي قرأها؛ و`0` تعني نهاية
الملف. البرنامج نفسه يستطيع عدّ الأسطر بمسح المخزن بحثاً عن `\n`
دون حمل الملف كله أبداً.

**قراءة الأسطر.** عندما يكون السطر هو الوحدة، `os.read_lines` هو الشكل
القصير - يزيل نهايات الأسطر:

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

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `text.split('\n').len` | يعدّ سطراً إضافياً عندما ينتهي الملف بسطر جديد | `text.split_into_lines().len` |
| `text.split(' ').len` | يعدّ كلمات فارغة للمسافات المتكررة وعلامات الجدولة والأسطر الجديدة | `text.fields().len` |
| `os.read_file(path)` بلا معالج | خطأ تصريف: `os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | أضف `or { ... }` أو `!` |
| `fn main() !` | خطأ تصريف: `function main cannot return values` | عالج الأخطاء داخل `main`، أو انقل المنطق إلى دالة مساعدة تعيد `!` |
| كود بعد `exit()` | تحذير: كود غير قابل للوصول بعد استدعاء `@[noreturn]` | احذفه، أو أعد التنظيم |
| معالجة الأخطاء في `defer` | خطأ تصريف: تمرير الأخطاء غير مسموح داخل بلوكات `defer` | عالج الخطأ هناك: `os.rm(path) or {}` |
| ملف `_test.v` لا يرى دالة شقيقة | يبلّغ `v test` عن `unknown function` | أعلن `module main` في الملفين، أو انقل الكود إلى وحدة مسمّاة |

## مرجع

| API | التوقيع (كما يُستخدم) | ملاحظات |
|---|---|---|
| `os.args` | `[]string` | `[0]` هو الملف التنفيذي |
| `os.read_file(path)` | `!string` | الملف كله في الذاكرة |
| `os.read_lines(path)` | `![]string` | نهايات الأسطر مزالة |
| `os.write_file(path, text)` | `!` | ينشئ أو يقتطع |
| `os.open(path)` | `!File` | لقراءات البث |
| `os.get_raw_stdin()` | `[]u8` | بايتات من المدخل القياسي |
| `os.input(prompt)` | `string` | سطر تفاعلي |
| `exit(code)` | noreturn | حالة خروج العملية |
| `eprintln(s)` | - | الخطأ القياسي |
| `text.split_into_lines()` | `[]string` | يعالج `\n`، `\r\n`، `\r` |
| `text.fields()` | `[]string` | يقسّم على أي مسافات بيضاء |
| `text.len` / `text.len_utf8()` | `int` | بايتات / نقاط ترميز |

## تمارين

1. أضف علماً `-L` يطبع فقط طول أطول سطر، باستخدام
   `os.read_lines` وحلقة.
2. اجعل `wordcount` يطبع سطراً لكل ملف قبل الإجمالي، مثل
   `a.txt: 2 5 24`، ويبقي المجموع الكلي في النهاية.
3. أعطِ الأداة علماً `--help` يطبع الاستخدام ويخرج بالرمز
   `0`، واجعل العلم الخاطئ يخرج بالرمز `2`.

بعد ذلك، [الفصل 13: الميزات الوظيفية](ch13-functional-features.md) ينتقل
إلى الجانب الوظيفي من V.
