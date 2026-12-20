# C کو کال کرنا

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

تین لکیریں کام کرتی ہیں:

- `#include <math.h>` بنا ہوا C میں پیسٹ ہوتا ہے، تاکہ C کمپائلر
  اصل اعلان دیکھے۔
- `fn C.sqrt(f64) f64` صرف اسی فنکشن کا دوبارہ اعلان کرتا ہے جسے آپ بلاتے ہیں، V ٹائپس کے ساتھ۔ V
  ہیڈر پارس نہیں کرتا، اس لیے جب تک آپ یہ لائن نہ لکھیں اسے `sqrt` کے بارے میں کچھ معلوم نہیں۔ اسے
  کوئی باڈی درکار نہیں - عمل درآمد C لائبریری میں رہتا ہے۔
- `#flag linux -lm` صرف لینکس پر C لنکر کو `-lm` دیتا ہے، جہاں `sqrt`
  میتھ لائبریری میں رہتا ہے۔ ونڈوز پر لائن نظر انداز ہو جاتی ہے اور پروگرام
  پھر بھی بنتا ہے۔

`C.` اعلان میں پیرامیٹر کے نام اختیاری ہیں؛ صرف ٹائپس اہم ہیں۔

## C اسٹرنگ لٹرلز

جو C فنکشنز متن لیتے ہیں وہ عام طور پر `char*` لیتے ہیں۔ V میں C اسٹرنگ
لٹرل `c'...'` سے لکھیں - یہ صفر پر ختم ہونے والی C اسٹرنگ ہے، V اسٹرنگ نہیں:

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

`byteptr` خام بائٹس کی طرف پوائنٹر ہے - وہ ٹائپ جو `puts` اپنی C
اسٹرنگ دلیل کے لیے قبول کرتا ہے۔ `c'...'` عام V اسٹرنگز کے برعکس انٹرپولیشن **نہیں** کرتا:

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

یہ لفظی متن `hello ${name}` پرنٹ کرتا ہے۔ پہلے V طرف اسٹرنگ بنائیں،
پھر اس کی C نمائندگی دیں۔

## V اسٹرنگز C کو دینا

V اسٹرنگ صفر پر ختم ہوتی ہے، اور اس کی `str` فیلڈ بنیادی `char*` ہے۔
پیرامیٹر کو `charptr` (یا `&char`) اعلان کریں اور `s.str` دیں:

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

`uint` واپسی قدر کے لیے C کے `size_t` سے مطابقت رکھتا ہے۔ V اسٹرنگ اس وقت تک زندہ رہنی چاہیے جب تک C
پوائنٹر استعمال کرے - جس کی یہاں ضمانت ہے، کیونکہ کال `s` کے اسکوپ سے باہر جانے سے پہلے واپس آ جاتی ہے۔

دوسری طرف واپس آتے ہوئے، `cstring_to_vstring` کسی C اسٹرنگ کو V
اسٹرنگ میں کاپی کرتا ہے۔ یہ غیر محفوظ ہے کیونکہ V جانچ نہیں سکتا کہ پوائنٹر درست ہے یا
ختم شدہ:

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

## ویریڈک C فنکشنز

`printf` اور اس کا خاندان فارمیٹ کے ساتھ متغیر تعداد میں دلیلیں لیتا ہے۔ V
انہیں `...voidptr` کے طور پر اعلان کرتا ہے، اور فارمیٹ پیرامیٹر کو `const_format &char`
تاکہ `const` ضائع نہ ہو:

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

V اسٹرنگ کے لیے `name.str` دیں اور اعداد کے لیے خود قدر۔ C کمپائلر
دلیلوں کے خلاف فارمیٹ کی جانچ نہیں کر سکتا - غلط `%` اسپیسفائر غیر متعین سلوک ہے، V کی خرابی نہیں۔
