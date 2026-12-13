# अध्याय 12: I/O प्रोजेक्ट: CLI टूल बनाना

कमांड-लाइन टूल असली प्रोग्राम की सबसे छोटी उपयोगी शक्ल है: यह
आर्ग्युमेंट्स पढ़ता है, फ़ाइलें खोलता है, एरर्स संभालता है, आउटपुट लिखता है, और ऐसा एग्ज़िट
कोड लौटाता है जिस पर शेल काम कर सके। यह अध्याय एक बनाता है - `wordcount`, `wc` का छोटा
क्लोन - और इससे पिछले अध्यायों की हर चीज़ एक साथ अभ्यास में आती है।

तैयार टूल फ़ाइलों में या स्टैंडर्ड
इनपुट पर लाइनें, शब्द और अक्षर गिनता है, `-l`, `-w` और `-c` फ़्लैग स्वीकार करता है, एक फ़ाइल
न मिलने पर भी चलता रहता है, और जब कुछ फ़ेल हो तो गैर-शून्य कोड से बाहर निकलता है। हर हिस्सा
पूरा प्रोग्राम दिखाया गया है, इसलिए पढ़ते हुए हर एक को चला सकते हैं।

## हम क्या बना रहे हैं

```
wordcount/
  v.mod
  main.v
```

इतने छोटे टूल के लिए एक फ़ाइल काफी है। `main.v` में गिनती का लॉजिक,
आर्ग्युमेंट पार्सर और `fn main` हैं; बाद में इसके बगल एक टेस्ट फ़ाइल आती है।

## प्रोजेक्ट सेटअप

`v init` मॉड्यूल फ़ाइल और हैलो-वर्ल्ड `main.v` बनाता है:

```bash
mkdir wordcount
cd wordcount
v init
```

यह प्रोजेक्ट नाम वाला `v.mod` लिखता है, और एक `main.v` जो
`Hello World!` प्रिंट करता है। यहाँ से हम `main.v` को अपने कोड से बदलते हैं और इसे
`v run .` से चलाते हैं।

## मूल बातें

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

### चरण 3: लाइनें, शब्द और अक्षर गिनना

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

### चरण 4: कई फ़ाइलें, और ऐसे एरर जो चलना न रोकें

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

### चरण 5: stdin और एग्ज़िट कोड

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

### चरण 6: फ़्लैग

असली टूल पाथ के साथ-साथ ऑप्शन भी पढ़ते हैं। हर आर्ग्युमेंट पर एक `match`
छोटे टूल के लिए काफी है:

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

GNU-शैली पार्सरों के लिए स्टैंडर्ड लाइब्रेरी में `flag` मॉड्यूल भी आता है; ऑप्शन
सूची मुट्ठी भर से बढ़ जाए तो उसे इस्तेमाल करना ठीक है।

### चरण 7: पूरा टूल

टुकड़ों को जोड़कर - आर्ग्युमेंट्स, फ़ाइलें या stdin, एरर रिपोर्टिंग और
एक एग्ज़िट कोड:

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

यह ब्लॉक `v no_run` चिह्नित है क्योंकि बिना आर्ग्युमेंट शुरू होने पर यह stdin पढ़ता है -
टेस्ट हार्नेस में चलाने पर यह हमेशा इनपुट का इंतज़ार करता रहेगा। यह
फिर भी CI से कंपाइल होता है, और आप इसे खुद चला सकते हैं:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` स्टैंडर्ड एरर पर लिखता है, इसलिए एरर लाइनें स्टैंडर्ड आउटपुट पर गिनती के साथ कभी नहीं मिलतीं -
गिनती पाइप करने योग्य बनी रहती है।

## गिनती के कोड की टेस्टिंग

छोटे फ़ंक्शन के लिए `assert` ही पूरा टेस्टिंग फ़्रेमवर्क है:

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

किसी प्रोजेक्ट में हर `test_` फ़ंक्शन किसी `_test.v` फ़ाइल में रहता है और `v test .`
उन्हें चलाता है:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

यहाँ दो बातें मायने रखती हैं। इस V वर्ज़न में बगल की फ़ाइलों के फ़ंक्शन देखने के लिए
टेस्ट फ़ाइल को `module main` घोषित करना पड़ता है - बिना उस घोषणा के
`v test .` रिपोर्ट करता है `unknown function: word_count`। और टेस्ट फ़ाइल में
`fn main` नहीं होता; रनर `v test` देता है।

```bash
v test .
```

## गहराई में जाना

**बाइट्स अक्षर नहीं हैं।** `text.len` UTF-8 बाइट गिनता है, इसलिए `'héllo'` 6 बाइट है लेकिन 5 अक्षर।
`len_utf8()` कोड पॉइंट गिनता है:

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

`wc -c` क्लोन के लिए बाइट्स सही हैं; UI में "अक्षर" के लिए,
`len_utf8()` इस्तेमाल करें। दोनों में से कोई ग्राफ़ीम क्लस्टर्स नहीं गिनता -
स्किन-टोन मॉडिफ़ायर वाला एक इमोजी कई कोड पॉइंट है - इसलिए `graphemes()` मौजूद है।

**लाइन एंडिंग्स।** `split_into_lines()` `\n`, `\r\n` और `\r` स्वीकार करता है, और
टर्मिनेटर छोड़ देता है। `fields()` सिर्फ़ स्पेस, टैब और न्यूलाइन को
व्हाइटस्पेस मानता है, इसलिए भटका हुआ `\r` किसी शब्द से चिपका रहता है। जल्दी सामान्य करें।

**बड़ी फ़ाइल स्ट्रीम करना।** `os.read_file` पूरी फ़ाइल मेमोरी में लोड करता है।
कई गीगाबाइट के लॉग के लिए, एक बार में एक बफ़र पढ़ें:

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

`read` बफ़र भरता है और बताता है कि कितने बाइट पढ़े; `0` का मतलब फ़ाइल का अंत।
वही प्रोग्राम बफ़र में `\n` खोजकर लाइनें गिन सकता है, पूरी फ़ाइल कभी रखे बिना।

**लाइनें पढ़ना।** जब लाइन ही इकाई हो, `os.read_lines` छोटा रूप है - यह
लाइन टर्मिनेटर छोड़ देता है:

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

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| `text.split('\n').len` | फ़ाइल न्यूलाइन पर खत्म हो तो एक अतिरिक्त लाइन गिनता है | `text.split_into_lines().len` |
| `text.split(' ').len` | दोहराए स्पेस, टैब और न्यूलाइन के लिए खाली शब्द गिनता है | `text.fields().len` |
| बिना हैंडलर `os.read_file(path)` | कंपाइल एरर: `os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | `or { ... }` या `!` जोड़ें |
| `fn main() !` | कंपाइल एरर: `function main cannot return values` | एरर्स `main` के अंदर संभालें, या लॉजिक को `!` लौटाने वाले हेल्पर में ले जाएँ |
| `exit()` के बाद कोड | चेतावनी: `@[noreturn]` कॉल के बाद अगम्य कोड | उसे मिटाएँ, या संरचना बदलें |
| `defer` में एरर हैंडलिंग | कंपाइल एरर: `defer` ब्लॉकों के अंदर एरर फैलाना मना है | एरर वहीं संभालें: `os.rm(path) or {}` |
| `_test.v` फ़ाइल बगल का फ़ंक्शन न देख पाए | `v test` रिपोर्ट करता है `unknown function` | दोनों फ़ाइलों में `module main` घोषित करें, या कोड को नामित मॉड्यूल में ले जाएँ |

## रेफरेंस

| API | सिग्नेचर (जैसे इस्तेमाल हुआ) | नोट्स |
|---|---|---|
| `os.args` | `[]string` | `[0]` एक्ज़ीक्यूटेबल है |
| `os.read_file(path)` | `!string` | पूरी फ़ाइल मेमोरी में |
| `os.read_lines(path)` | `![]string` | टर्मिनेटर हटा हुआ |
| `os.write_file(path, text)` | `!` | बनाता या ट्रंकेट करता है |
| `os.open(path)` | `!File` | स्ट्रीमिंग पढ़ाई के लिए |
| `os.get_raw_stdin()` | `[]u8` | स्टैंडर्ड इनपुट से बाइट्स |
| `os.input(prompt)` | `string` | इंटरैक्टिव लाइन |
| `exit(code)` | noreturn | प्रोसेस एग्ज़िट स्टेटस |
| `eprintln(s)` | - | स्टैंडर्ड एरर |
| `text.split_into_lines()` | `[]string` | `\n`, `\r\n`, `\r` संभालता है |
| `text.fields()` | `[]string` | किसी भी व्हाइटस्पेस पर बाँटता है |
| `text.len` / `text.len_utf8()` | `int` | बाइट्स / कोड पॉइंट्स |

## एक्सरसाइज़

1. एक `-L` फ़्लैग जोड़ें जो सिर्फ़ सबसे लंबी लाइन की लंबाई प्रिंट करे,
   `os.read_lines` और एक लूप से।
2. `wordcount` कुल से पहले हर फ़ाइल की लाइन प्रिंट करे, जैसे
   `a.txt: 2 5 24`, और कुल योग अंत में रहे।
3. टूल को `--help` फ़्लैग दें जो usage प्रिंट करके कोड
   `0` से निकले, और गलत फ़्लैग कोड `2` से निकले।

अगला, [अध्याय 13: फ़ंक्शनल फ़ीचर्स](ch13-functional-features.md) V के फ़ंक्शनल पक्ष की ओर मुड़ता है।
