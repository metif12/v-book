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

## In this chapter

- [The Project](ch12-01-the-project.md)
- [Reading Input](ch12-02-reading-input.md)
- [Counting and Multiple Files](ch12-03-counting-and-multiple-files.md)
- [Flags and the Complete Tool](ch12-04-flags-and-the-complete-tool.md)
- [Testing the Tool](ch12-05-testing-the-tool.md)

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
