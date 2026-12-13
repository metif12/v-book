# अध्याय 16: C इंटरॉप

V C में कंपाइल होता है, और इसीलिए C इंटरॉप असामान्य रूप से सीधा है: आप एक C
हेडर शामिल करते हैं, जो फ़ंक्शन चाहिए उन्हें V की तरफ़ दोबारा घोषित करते हैं, और उन्हें कॉल करते हैं। वही
दरवाज़ा दोनों तरफ़ खुलता है - `@[export]` चिह्नित V फ़ंक्शन C से लिंक किया जा सकता है।
यह अध्याय C कॉल करना, C से कॉल होना, और वे टाइप व मेमोरी नियम कवर करता है जो तय करते हैं कि सीमा सुरक्षित है या नहीं।

`C.` कॉल जहाँ हो सके `foo.c.v` नाम की फ़ाइलों में रखें: सफ़िक्स कंपाइलर (और पाठकों) को
बताता है कि फ़ाइल बैकएंड-विशिष्ट है, और `-Wimpure-v` को सामान्य कोड में घुसे इंटरॉप को
चिह्नित करने देता है।

## मूल बातें

### C फ़ंक्शन कॉल करना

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

तीन लाइनें काम करती हैं:

- `#include <math.h>` जनरेट हुए C में चिपका दिया जाता है, इसलिए C कंपाइलर असली
  डिक्लेरेशन देखता है।
- `fn C.sqrt(f64) f64` सिर्फ़ उसी फ़ंक्शन को दोबारा घोषित करता है जिसे आप कॉल करते हैं, V टाइप्स के साथ। V
  हेडर पार्स नहीं करता, इसलिए यह लाइन लिखने तक उसे `sqrt` के बारे में कुछ नहीं पता। इसे कोई
  बॉडी नहीं चाहिए - इम्प्लीमेंटेशन C लाइब्रेरी में रहता है।
- `#flag linux -lm` सिर्फ़ Linux पर C लिंकर को `-lm` भेजता है, जहाँ `sqrt`
  मैथ लाइब्रेरी में है। Windows पर वह लाइन अनदेखी होती है और प्रोग्राम
  फिर भी बन जाता है।

`C.` डिक्लेरेशन में पैरामीटर नाम वैकल्पिक हैं; सिर्फ़ टाइप्स मायने रखते हैं।

### C स्ट्रिंग लिटरल

जो C फ़ंक्शन टेक्स्ट लेते हैं वे आम तौर पर `char*` लेते हैं। V में, C स्ट्रिंग
लिटरल `c'...'` से लिखें - यह ज़ीरो-टर्मिनेटेड C स्ट्रिंग है, V स्ट्रिंग नहीं:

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

`byteptr` कच्चे बाइट्स का पॉइंटर है - वह टाइप जो `puts` अपने C
स्ट्रिंग आर्ग्युमेंट के लिए स्वीकार करता है। साधारण V स्ट्रिंग्स के विपरीत `c'...'` इंटरपोलेट **नहीं** करता:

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

यह सीधा टेक्स्ट `hello ${name}` प्रिंट करता है। पहले V की तरफ़ स्ट्रिंग बनाएँ,
फिर उसका C रूप दें।

### V स्ट्रिंग्स C को देना

V स्ट्रिंग ज़ीरो-टर्मिनेटेड है, और उसका `str` फ़ील्ड अंडरलाइंग `char*` है।
पैरामीटर को `charptr` (या `&char`) घोषित करें और `s.str` दें:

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

रिटर्न वैल्यू के लिए `uint` C के `size_t` से मेल खाता है। जब तक C पॉइंटर इस्तेमाल करता है V स्ट्रिंग
जीवित रहनी चाहिए - जो यहाँ गारंटीड है, क्योंकि कॉल `s` के स्कोप से बाहर जाने से पहले लौट आता है।

दूसरी दिशा में, `cstring_to_vstring` किसी C स्ट्रिंग को V
स्ट्रिंग में कॉपी करता है। यह असुरक्षित है क्योंकि V जाँच नहीं सकता कि पॉइंटर मान्य है या
टर्मिनेटेड:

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

### वेरिएडिक C फ़ंक्शन

`printf` और उसका परिवार एक फ़ॉर्मेट के साथ चर संख्या में आर्ग्युमेंट लेता है। V
उन्हें `...voidptr` के रूप में घोषित करता है, और फ़ॉर्मेट पैरामीटर को `const_format &char`
ताकि `const` न खोए:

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

V स्ट्रिंग के लिए `name.str` दें और नंबरों के लिए खुद वैल्यू। C कंपाइलर
फ़ॉर्मेट को आर्ग्युमेंट्स से जाँच नहीं सकता - गलत `%` स्पेसिफ़ायर अपरिभाषित व्यवहार है, V एरर नहीं।

### कॉलबैक

जो C फ़ंक्शन फ़ंक्शन पॉइंटर लेता है वह मिलते सिग्नेचर वाला V फ़ंक्शन स्वीकार करता है।
`atexit` सबसे छोटा उदाहरण है:

```v
#include <stdio.h>
#include <stdlib.h>

fn C.atexit(fn ())

fn goodbye() {
	println('goodbye from V')
}

fn main() {
	C.atexit(goodbye)
	println('main ends')
}
```
```output
main ends
goodbye from V
```

ज़्यादा दिलचस्प केस `qsort` है, जहाँ C आपका तुलना फ़ंक्शन कई बार कॉल करता है:

```v
#include <stdlib.h>

fn C.qsort(base voidptr, nmemb uint, size uint, compar fn (const_a voidptr, const_b voidptr) int)

fn compare(a voidptr, b voidptr) int {
	va := unsafe { &int(a) }
	vb := unsafe { &int(b) }
	return *va - *vb
}

fn main() {
	mut nums := [3, 1, 2]
	C.qsort(nums.data, nums.len, sizeof(int), compare)
	println(nums)
}
```
```output
[1, 2, 3]
```

कॉलबैक को बिना टाइप के पॉइंटर्स मिलते हैं, इसलिए वह उन्हें
`unsafe` के अंदर `&int` में कास्ट करता है। `nums.data` ऐरे का बफ़र है, `nums.len` उसकी लंबाई, और
`sizeof(int)` एलिमेंट का साइज़ - तीनों वही हैं जो `qsort` चाहता है।

### C से V कॉल करना

जो फ़ंक्शन C को दिखने चाहिए उन्हें `@[export: 'name']` से चिह्नित करें:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

इसे शेयर्ड लाइब्रेरी के रूप में बनाएँ:

```bash
v -shared -o libvmath.so mylib.v
```

C की तरफ़, एक्सपोर्ट किया सिंबल `v_add` है:

```c
#include <stdio.h>

// V's int is 64-bit on 64-bit targets: match it with long long.
extern long long v_add(long long a, long long b);

int main() {
	printf("%lld\n", v_add(2, 3));
	return 0;
}
```

```bash
gcc main.c libvmath.so -o main
```

लाइब्रेरी में सिर्फ़ `@[export]` फ़ंक्शन दिखते हैं - सादा V फ़ंक्शन नहीं।
अगर C की तरफ़ किसी बड़े बिल्ड का हिस्सा है, तो V से C सोर्स माँगकर खुद कंपाइल भी कर सकते हैं:

```bash
v -o out.c mylib.v
```

## गहराई में जाना

### C structs

C struct को `struct C.Name` के रूप में दोबारा घोषित किया जाता है। आपको सिर्फ़ वे फ़ील्ड्स चाहिए जो आप इस्तेमाल करते हैं,
लेकिन उनके टाइप और क्रम C परिभाषा से मेल खाने चाहिए। C का `int` 32-बिट है, इसलिए
फ़ील्ड टाइप `i32` है - V का अपना `int` 64-बिट टार्गेट पर 64-बिट है:

```v
#include <time.h>

struct C.tm {
	tm_sec  i32
	tm_min  i32
	tm_hour i32
	tm_mday i32
	tm_mon  i32
	tm_year i32
}

fn C.gmtime(&i64) &C.tm

fn main() {
	t := i64(0)
	tm := C.gmtime(&t)
	println('${tm.tm_year + 1900}-${tm.tm_mon + 1}-${tm.tm_mday}')
}
```
```output
1970-1-1
```

एपॉक एक तय टाइमस्टैम्प है, इसलिए आउटपुट आज की तारीख पर निर्भर नहीं।
`C.gmtime` पॉइंटर लौटाता है, और V फ़ील्ड्स को अपने आप डीरेफरेंस करता है।

जब C टाइप किसी अनाम struct का typedef हो, तो `@[typedef]` जोड़ें। `FILE` जैसे अपारदर्शी
हैंडल को सिर्फ़ नाम चाहिए - कोई फ़ील्ड नहीं - क्योंकि V पॉइंटर के अलावा कुछ नहीं छूता:

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### डायरेक्टिव्स और फ़्लैग

| डायरेक्टिव | असर |
|---|---|
| `#include "file.h"` | जनरेट हुए C में हेडर चिपकाएँ |
| `#include <file.h>` | वही, सिस्टम हेडर के लिए |
| `#flag -lm` | C कंपाइलर/लिंकर को फ़्लैग भेजें |
| `#flag -I/path` | एक इन्क्लूड डायरेक्टरी जोड़ें |
| `#flag -L/path` | एक लाइब्रेरी डायरेक्टरी जोड़ें |
| `#flag linux -lm` | फ़्लैग सिर्फ़ Linux टार्गेट पर लागू करें |

हर फ़्लैग अपनी लाइन पर। `#include` सिर्फ़ C की तरफ़ असर करता है: V को जो कुछ आप कॉल करें, उसके लिए
`fn C.` डिक्लेरेशन अब भी चाहिए।

### सीमा के पार टाइप्स

| C | V |
|---|---|
| `int` (struct फ़ील्ड) | `i32` |
| `int` (फ़ंक्शन सिग्नेचर) | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr` or `&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| फ़ंक्शन पॉइंटर | `fn (...) ...` |

`C.int` V एक्सप्रेशन में इस्तेमाल होने लायक टाइप नहीं है - `C.int(42)` अनजाने C
फ़ंक्शन के बारे में एरर है। V के अपने टाइप्स इस्तेमाल करें; ऊपर का मैपिंग वही है जो C
की तरफ़ दिखेगा।

### `unsafe` और मेमोरी

पॉइंटर कास्ट और C पॉइंटर से पढ़ने के लिए `unsafe` चाहिए:

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

जो नियम इसे सही रखते हैं:

- C को दिया पॉइंटर तब तक मान्य रहना चाहिए जब तक C उसे इस्तेमाल करता है। मालिक V वैल्यू को
  स्कोप से बाहर न जाने दें, और GC को उसे हिलाने न दें।
- V में रखा C पॉइंटर उस C ऑब्जेक्ट से ज़्यादा न जिए जिसकी ओर वह इशारा करता है।
- हर `unsafe` ब्लॉक छोटा रखें और कमेंट करें कि कास्ट मान्य क्यों है।

### C को V में अनुवाद करना

`v translate` C सोर्स को V में बदलता है:

```bash
v translate myheader.h
```

यह बाहरी C2V टूल पर निर्भर है, जिसे V पहली बार इस्तेमाल पर `~/.vmodules/c2v`
में डाउनलोड करता है। नतीजा एक शुरुआती बिंदु है: अनूदित कोड अक्सर सफ़ाई मांगता है, और
V-विशिष्ट टाइप्स (`char*` के बजाय `string`) हाथ से अपनाने पड़ते हैं।

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| `C.int(42)` | कंपाइल एरर: unknown C function | `i32(42)` या `int(42)` इस्तेमाल करें |
| `c'hello ${name}'` | टेक्स्ट जैसा है वैसा लिया जाता है | V स्ट्रिंग बनाएँ, `.str` दें |
| कोई `fn C.` डिक्लेरेशन नहीं | कंपाइल एरर: unknown function | C फ़ंक्शन को V टाइप्स से घोषित करें |
| `#include` छूटा | V एरर नहीं, C कंपाइलर एरर | हेडर जोड़ें |
| Linux पर `-lm` छूटा | `sqrt`, `sin`, ... के लिए लिंकर एरर | `#flag linux -lm` |
| दोबारा घोषित C struct में `int` फ़ील्ड | 64-बिट पर गलत साइज़ और लेआउट | `i32` इस्तेमाल करें |
| मालिक मरने के बाद C पॉइंटर पढ़ना | अपरिभाषित व्यवहार | मालिक को जीवित रखें |
| `unsafe` के बाहर `cstring_to_vstring(p)` | असुरक्षित कॉल के बारे में कंपाइलर चेतावनी | इसे `unsafe { }` में लपेटें |

## रेफरेंस

| रूप | अर्थ |
|---|---|
| `#include <x.h>` | C हेडर शामिल करें |
| `#flag -lm` | कंपाइलर/लिंकर फ़्लैग भेजें |
| `fn C.name(args) ret` | C फ़ंक्शन घोषित करें |
| `c'text'` | C स्ट्रिंग लिटरल (कोई इंटरपोलेशन नहीं) |
| `s.str` | V स्ट्रिंग के पीछे का `char*` |
| `unsafe { cstring_to_vstring(p) }` | C स्ट्रिंग को V स्ट्रिंग में कॉपी करें |
| `struct C.Name { ... }` | C struct दोबारा घोषित करें |
| `@[typedef] struct C.Name {}` | typedef किया C struct दोबारा घोषित करें |
| `@[export: 'name']` | V फ़ंक्शन C को एक्सपोर्ट करें |
| `voidptr` / `byteptr` / `charptr` | बिना टाइप / बाइट / टेक्स्ट पॉइंटर्स |
| `v -shared -o lib.so file.v` | शेयर्ड लाइब्रेरी बनाएँ |
| `v -o out.c file.v` | कंपाइल करने के बजाय C निकालें |
| `v translate file.c` | C को V में अनुवाद करें (C2V चाहिए) |

## एक्सरसाइज़

1. `int` के लिए `<stdlib.h>` से C का `abs` घोषित करके कॉल करें, फिर `f64` के लिए `<math.h>` से C का `fabs`।
2. एक V फ़ंक्शन `fn clamp(x int, lo int, hi int) int` लिखें, उसे `v_clamp` के रूप में एक्सपोर्ट करें, और शेयर्ड लाइब्रेरी के रूप में बनाएँ। सिंबल `objdump -p lib.dll | findstr v_clamp` (या Unix पर `nm`) से जाँचें।
3. C में `qsort` और एक V कॉलबैक से स्ट्रिंग्स का ऐरे सॉर्ट करें। संकेत: एलिमेंट्स `&char` पॉइंटर्स हैं, और कॉलबैक दो `&&char` वैल्यूज़ की `C.strcmp` से तुलना करता है।

## अगला

[अध्याय 17: एडवांस्ड फ़ीचर्स](ch17-advanced-features.md)
