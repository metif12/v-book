# Counting and Multiple Files

भोला संस्करण दो दिलचस्प तरह से गलत है। `split('\n')` उस फ़ाइल के लिए एक
अतिरिक्त लाइन गिनता है जो न्यूलाइन पर खत्म होती है, और `split(' ')` दो स्पेस के हर
क्रम को एक खाली शब्द मान लेता है:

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

`split_into_lines()` लाइन एंडिंग्स पर बाँटता है और आखिरी खाली लाइन नहीं गढ़ता।
`fields()` व्हाइटस्पेस के किसी भी क्रम पर बाँटता है - स्पेस, टैब, न्यूलाइन।
स्ट्रिंग पर `len` एक फ़ील्ड है: बाइट्स की संख्या।

काउंटरों को एक struct में लपेटें ताकि बाकी प्रोग्राम उन्हें एक वैल्यू के रूप में
इधर-उधर दे सके:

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

`replace` गिनने से पहले Windows लाइन एंडिंग्स को सामान्य करता है। यह
सजावट नहीं है: `split_into_lines()` `\r` हटा देता है, लेकिन `fields()` नहीं, इसलिए
CRLF फ़ाइल में हर शब्द के अंत में `\r` चिपका रह जाता।

## चरण 4: कई फ़ाइलें, और ऐसे एरर जो चलना न रोकें

`for` लूप और `or` ब्लॉक में `continue` सामान्य CLI व्यवहार देते हैं:
खराब फ़ाइल की खबर दो, अच्छी चलती रहने दो:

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

एरर के लिए प्रोडक्शन में `exit(1)` चुनते, लेकिन बीच में बाहर निकलने से
बाकी फ़ाइलें छूट जातीं, इसलिए टूल फ़ेलियर दर्ज करता है और अंत में बाहर निकलता है।

## चरण 5: stdin और एग्ज़िट कोड

बिना फ़ाइल आर्ग्युमेंट के एक Unix फ़िल्टर स्टैंडर्ड इनपुट पढ़ता है।
`os.get_raw_stdin()` कच्चे बाइट्स लौटाता है; `bytestr()` उन्हें
स्ट्रिंग बना देता है। यह ब्लॉक `v no_run` है क्योंकि यह इनपुट खत्म होने का इंतज़ार करता है - इसे
पाइप के साथ चलाएँ, इंटरैक्टिव तरीके से नहीं:

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

`echo 'one two' | wordcount` जैसा पाइप्ड इनपुट इसे खिलाता है। ध्यान दें कि
`get_raw_stdin` इनपुट खत्म होने का इंतज़ार करता है - यह पाइप और
रीडायरेक्ट के लिए है, किसी प्रॉम्प्ट के लिए नहीं। इंटरैक्टिव सवाल के लिए इसके बजाय
`os.input('name? ')` मौजूद है।

एग्ज़िट कोड वह तरीका है जिससे CLI शेल को सफलता बताता है। `exit(0)` का मतलब
सफलता, कोई भी गैर-शून्य वैल्यू फ़ेलियर, और शेल वह नंबर देखता है:
V प्रोग्राम में `exit(3)` `$LASTEXITCODE` (PowerShell) या `$?` (sh) को 3 बना देता है।
`exit` के बाद का कोड अगम्य है, और कंपाइलर उसकी चेतावनी देता है।
