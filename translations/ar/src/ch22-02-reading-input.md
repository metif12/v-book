# قراءة المدخلات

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
