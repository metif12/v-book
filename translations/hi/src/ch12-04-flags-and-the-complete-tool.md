# Flags and the Complete Tool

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

## चरण 7: पूरा टूल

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
