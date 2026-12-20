# C को कॉल करना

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

## C स्ट्रिंग लिटरल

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

## V स्ट्रिंग्स C को देना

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

## वेरिएडिक C फ़ंक्शन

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
