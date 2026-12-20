# डीबगिंग और स्क्रिप्ट

V ships a small debugger. Put `$dbg` where you want to stop, run the program, and a REPL opens with the scope ready:

```v no_run
fn main() {
	for i in 0 .. 3 {
		$dbg
		println(i)
	}
}
```

Commands include `scope`, `p <var>`, `w`/`u` to watch and unwatch, `l` to list source, `bt` for a backtrace, `c` to continue and `q` to quit. For C-level debugging, build with `-g` (V source locations) or `-cg` (C locations) and open the binary in `gdb` or `lldb`.

## Vsh scripts

A `.vsh` file is a V script: it runs without a separate compile step, and `os` is imported for you, so `mkdir()` works unqualified:

```bash
#!/usr/bin/env -S v
mkdir('build')!
execute('ls')
```

`v script.vsh` runs it, and on Unix-like systems `chmod +x` plus the shebang makes it directly executable. The book's own `tools/*.vsh` gates are written this way.

#### निदान: v doctor और v env

`v doctor` वह ब्यौरा प्रिंट करता है जो बग रिपोर्ट को चाहिए: कंपाइलर वर्ज़न, git
की स्थिति, एनवायरनमेंट, और मिला हुआ C टूलचेन। यह उस `vlib` को भी चिह्नित करता है जो `v` एक्ज़ीक्यूटेबल का न हो, या ऐसा चेकआउट जो उस
कमिट पर न हो जिससे V बना।

```bash
v doctor
```

`v env` कंपाइलर के इस्तेमाल होते सेटिंग्स प्रिंट करता है, हर एक अलग लाइन पर, उस वैल्यू के साथ जिस पर V लौटता जब कोई वेरिएबल सेट न हो - `VEXE`, `VROOT`, `VOS`,
`VARCH`, `VMODULES`, `VTMP`। एक नाम देने पर सिर्फ़ उसकी वैल्यू मिलती है, जो शेल सब्स्टीट्यूशन को चाहिए, और `-json` सबको एक ऑब्जेक्ट के रूप में देता है:

```bash
v env
v env VMODULES
v env -json
```

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## कवरेज

कवरेज दो चरणों का काम है: `-coverage` से कंपाइल करें, चलाएँ, फिर
काउंटर पढ़ें।

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

रनों के बीच कवरेज डायरेक्टरी मिटाएँ: काउंटर जुड़ते जाते हैं, इसलिए पुरानी डायरेक्टरी
ऐसी कवरेज बताती है जो अब मौजूद नहीं। कभी-कभी `-no-skip-unused` चाहिए ताकि सिर्फ़
रिफ़्लेक्शन से पहुँचने योग्य फ़ंक्शन कंपाइल हों और गिने जाएँ।

## कंपाइलर एरर छोटा करना

`v reduce` फ़ेल होते प्रोग्राम को सबसे छोटे उस सोर्स तक घटा देता है जो अब भी
एरर दोहराता है:

```bash
v reduce -m 'unknown function' bad.v
```

`-m` के बिना यह सिर्फ़ C कंपाइलेशन एरर खोजता है, इसलिए चेकर के एरर के लिए उसका टेक्स्ट देना पड़ता है। नतीजा मौजूदा फ़ोल्डर में `rpdc_<file>.v` में आता है।
इसे `v bug` के साथ जोड़ें, जो GitHub पर पहले से भरा इश्यू खोलता है, ताकि रिपोर्ट में आपकी बस संपादित होती फ़ाइल के बजाय
छोटा रिप्रोड्यूसर हो।

## समय नापना और दोहराना

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` तब जवाब है जब आप सोचें कि दो कमांडों में असल में कौन सस्ता है। `v repeat` एक कमांड कई बार चलाकर औसत और फैलाव बताता है,
`-w` वॉर्मअप रन, `-s` सीरीज़ और CI के लिए `-m`/`-f` रिग्रेशन सीमाओं के साथ।
`v retry` अनियमित नेटवर्क कॉल या व्यस्त पोर्ट के लिए है; `-r` और `-t` इसकी
सीमाएँ बदलते हैं, और कमांड से पहले `--` उसके अपने फ़्लैग V के पार्सर से बाहर रखता है।

## प्रोफ़ाइलिंग

प्रोफ़ाइलिंग कमांड नहीं, बिल्ड फ़्लैग है। `-profile` प्रोग्राम को इंस्ट्रूमेंट करता है, बाहर निकलते समय प्रोफ़ाइल लिखता है, और `-prof` छोटी वर्तनी है:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

रिपोर्ट में पाँच कॉलम हैं: कॉल गिनती, कुल समय, खास समय, औसत
समय, और फ़ंक्शन का नाम। खास समय वाला कॉलम ही दिखाता है कि प्रोग्राम असल में अपना समय कहाँ बिताता है, और उसी पर सॉर्ट करना चाहिए:

```bash
sort -n -k3 profile.txt | tail
```

काम के साथी:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

तेज़ माप के लिए प्रोग्राम के अंदर एक स्टॉपवॉच अक्सर काफ़ी है -
[परफ़ॉर्मेंस और बेंचमार्किंग](ch19-performance-and-benchmarking.md) में वह पैटर्न है।

