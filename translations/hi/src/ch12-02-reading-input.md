# Reading Input

### चरण 1: आर्ग्युमेंट्स पढ़ना

`os.args` प्रोसेस आर्ग्युमेंट की सूची है। इंडेक्स `0` खुद एक्ज़ीक्यूटेबल है,
इसलिए यूज़र के आर्ग्युमेंट `1` से शुरू होते हैं:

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

बिना आर्ग्युमेंट चलाएँ तो usage लाइन मिलती है। `wordcount notes.txt` के रूप में
चलाएँ तो `os.args[1]` `notes.txt` है।

### चरण 2: फ़ाइल पढ़ना

`os.read_file` `!string` लौटाता है: या तो फ़ाइल की सामग्री या एरर।
आपको result संभालना पड़ता है - V उस कॉल को कंपाइल नहीं करता जिसका एरर
अनदेखा हो:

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

`or { ... }` ब्लॉक सिर्फ़ फ़ेलियर पर चलता है, और उसके अंदर `err` एरर वैल्यू है।
`panic(err)` प्रोग्राम रोककर संदेश प्रिंट करता है; असली CLI इसके बजाय एक दोस्ताना
लाइन प्रिंट करके बाहर निकलता है, जो चरण 5 करता है।
