# استدعاء C

```v
#flag linux -lm
#include <math.h>

fn C.sqrt(f64) f64

fn main() {
	println(C.sqrt(16.0))
}
```
```output
4.0
```

ثلاثة أسطر تقوم بالعمل:

- `#include <math.h>` يُلصق في C المولَّد، فيرى مصرِّف C
  التعريف الحقيقي.
- `fn C.sqrt(f64) f64` يعيد تعريف الدالة التي تستدعيها فقط، بأنواع V. فـ V
  لا تحلل الترويسة، ولا تعرف شيئاً عن `sqrt` حتى تكتب
  هذا السطر. لا يحتاج إلى جسم - فالتنفيذ يعيش في مكتبة C.
- `#flag linux -lm` يمرر `-lm` إلى رابط C على Linux فقط، حيث يعيش `sqrt`
  في مكتبة الرياضيات. على Windows يُتجاهل السطر ويظل البرنامج
  يُبنى.

أسماء المعاملات اختيارية في تعريف `C.`؛ الأنواع وحدها تهم.

## حرفيات نصوص C

دوال C التي تأخذ نصاً تأخذ عادةً `char*`. في V، اكتب حرفي نص C
بـ `c'...'` - إنه نص C منتهٍ بصفر، لا نص V:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	C.puts(c'Hello, World!')
}
```
```output
Hello, World!
```

`byteptr` مؤشر إلى بايتات خام - النوع الذي يقبله `puts` لوسيط نص C.
و`c'...'` **لا** تستوفي، خلافاً لنصوص V العادية:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	name := 'V'
	println(name)
	C.puts(c'hello ${name}')
}
```
```output
V
hello ${name}
```

يطبع النص الحرفي `hello ${name}`. ابنِ النص على جانب V
أولاً، ثم مرّر تمثيله في C.

## تمرير نصوص V إلى C

نص V منتهٍ بصفر، وحقله `str` هو `char*` الأساس. عرّف المعامل
`charptr` (أو `&char`) ومرّر `s.str`:

```v
#include <string.h>

fn C.strlen(charptr) uint

fn main() {
	s := 'hello'
	println(s.len)
	println(C.strlen(charptr(s.str)))
	println(C.strlen(c'world'))
}
```
```output
5
5
5
```

`uint` يطابق `size_t` في C لقيمة الإرجاع. يجب أن يبقى نص V حياً
بينما يستخدم C المؤشر - وهذا مضمون هنا، لأن الاستدعاء يعود
قبل أن يخرج `s` من النطاق.

في الاتجاه الآخر، `cstring_to_vstring` ينسخ نص C إلى نص
V. إنه غير آمن لأن V لا تستطيع التحقق من صلاحية المؤشر أو انتهائه بصفر:

```v
#include <stdlib.h>

fn C.getenv(&char) &char

fn main() {
	p := C.getenv(c'PATH')
	if p == unsafe { nil } {
		println('PATH is not set')
		return
	}
	s := unsafe { cstring_to_vstring(p) }
	println(s.len > 0)
}
```
```output
true
```

## دوال C المتغيرة العدد

`printf` وعائلتها تأخذ صيغة زائد عدداً متغيراً من الوسائط. V
تعرّفها كـ `...voidptr`، ومعامل الصيغة كـ `const_format &char`
حتى لا تضيع `const`:

```v
#include <stdio.h>

fn C.printf(const_format &char, ...voidptr) int

fn main() {
	name := 'V'
	C.printf(c'hello %s\n', name.str)
	C.printf(c'number %d\n', 42)
}
```
```output
hello V
number 42
```

مرّر `name.str` لنص V والقيمة نفسها للأعداد. مصرِّف C
لا يستطيع التحقق من الصيغة مقابل الوسائط - محدد `%` خاطئ سلوك غير معرّف،
لا خطأ V.
