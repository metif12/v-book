# रोज़मर्रा के कमांड

V सोर्स कोड फॉर्मेट करता है। `v fmt` फॉर्मेट किया सोर्स स्टैंडर्ड आउटपुट पर लिखता है,
इसलिए फ़ाइल बदलने का काम `-w` करता है:

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` और `-c` दोनों जाँचते हैं, `-c` दोनों में तेज़ और `-verify`
दोनों में ज़्यादा सटीक। सेव पर आपको `-w` चाहिए। कोड का कोई ब्लॉक जैसा लिखा है वैसा ही छोड़ने के लिए उसे `// vfmt off` और `// vfmt on` में लपेटें।

डिफ़ॉल्ट रूप से `v fmt` हटाए गए `json` मॉड्यूल को `json2` में भी माइग्रेट करता है; इम्पोर्ट अछूते छोड़ने के लिए `-no-migrate-json2` दें।

## v vet

शक़ भरे कोड निर्माणों की रिपोर्ट करता है। इसका सरोकार कंपाइलेशन नहीं, सही होना और शक्ल है, इसलिए इसे `v test` से पहले चलाएँ:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

यह स्पेस इंडेंटेशन जैसी स्टाइल की चूकें भी पकड़ता है, जिससे यह उस फ़ाइल पर एक सस्ती दूसरी नज़र बन जाता है जो अभी `v fmt` से नहीं गुज़री।

## v test

किसी डायरेक्टरी या फ़ाइल की `_test.v` फ़ाइलें चलाता है:

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_` फ़ंक्शन अपने आप कॉल होते हैं, और उनके अंदर `assert` फ़ेलियर को उसकी जगह के साथ दर्ज करता है।

### कोई खास टेस्ट चलाना

`-run-only` एक ग्लोब पैटर्न लेता है, और सिर्फ़ मिलते `test_` फ़ंक्शन चलते हैं।
जिस फ़ाइल में कोई मिलता फ़ंक्शन न हो वह छोड़ दी जाती है:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

ग्लोब्स `*` और `?` सपोर्ट करते हैं - वे रेगुलर एक्सप्रेशन नहीं हैं। पैटर्न में एक टाइपो
किसी से नहीं मिलता, और V फिर भी सफलता बताता है, इसलिए कुल गिनती देखें।

### और टेस्ट विकल्प

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

#### ताज़ा रहना: v up और v clean

`v up` GitHub से V कंपाइलर अपडेट करता है, फिर बंडल किए TinyCC के अपडेट जाँचता है और जब कुछ बदला हो तो पुराने कैश साफ़ करता है:

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

बिल्ड अपनी एक्ज़ीक्यूटेबल सोर्स के बगल में छोड़ता है, उन्हीं के नाम पर। `v clean`
ठीक वही नाम हटाता है, और कुछ नहीं:

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

बिल्ड डिफ़ॉल्ट रूप से प्रति मॉड्यूल कैश होते हैं: बिना बदले मॉड्यूल अपने पार्स किए
डिक्लेरेशन और नेटिव ऑब्जेक्ट्स दोबारा इस्तेमाल करते हैं, इसीलिए किसी प्रोजेक्ट का दूसरा
बिल्ड बहुत तेज़ होता है। `-nocache` एक बिल्ड के लिए इसे बंद करता है, और जब आपको शक हो
कि कैश पुराना है तो `v wipe-cache` उसे हटा देता है। (पुराना `-usecache` फ़्लैग अब नहीं
है: कैशिंग बस चालू है।)

## v doc

डॉक कमेंट्स से किसी मॉड्यूल का डॉक्युमेंटेशन बनाता है। मॉड्यूल का नाम दिया जाता है,
उसकी ओर इशारा नहीं किया जाता:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` एक साथ हर स्टैंडर्ड लाइब्रेरी मॉड्यूल का डॉक्युमेंटेशन रेंडर करता है। `-all` प्राइवेट डिक्लेरेशन भी शामिल करता है, `-os cross` हर
प्लेटफ़ॉर्म के सिंबल डॉक्युमेंट करता है, और `-check-examples` डॉक
कमेंट्स के उदाहरणों को बिना चलाए कंपाइल करता है।
## कंपाइलर से कोड पढ़ना

तीन कमांड हर फ़ाइल पढ़े बिना कोडबेस के बारे में सवालों के जवाब देते हैं:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` बिना `-p` प्रिंट करने के बजाय `site/main.json` लिखता है। `v where`
एक प्रकार (`fn`, `struct`, `method`, `enum`, `const`, ...) और एक नाम लेता है, और
vlib में भी खोजता है जब तक `-mod main` इसे प्रोजेक्ट तक न रखे। `v mod why`
हर लाइन पर एक मॉड्यूल प्रिंट करता है, प्रोजेक्ट से उस तक जिसके बारे में आपने पूछा;
जिस मॉड्यूल को कोई इम्पोर्ट नहीं करता उसके लिए यह वही कहता है, और यही वह केस है जिस पर कुछ करना चाहिए।

## प्रोजेक्ट हाइजीन

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` डॉक्युमेंटेशन न होने पर गैर-शून्य कोड से निकलता है, और यही CI
रूप है। `v check-md` Markdown फ़ाइल में V उदाहरण कंपाइल करता है - वही विचार
जो इस पुस्तक के अपने `tools/code_check.vsh` का है - और टूटे या बिना फॉर्मेट हुए ब्लॉक रिपोर्ट करता है। `v bump` `v.mod` (या आपके दिए फ़ाइलों) में पहली वर्ज़न जैसी लाइन खोजकर उसे एक बढ़ा देता है।

## फ़ाइलें एम्बेड करना

`v bin2v` मनचाही फ़ाइलों को V कॉन्स्टेंट्स में बदल देता है, ताकि प्रोग्राम अपनी
इमेजें और फ़ॉन्ट डिस्क से पढ़ने के बजाय साथ ले जा सके:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

बनी फ़ाइल में `logo_png` और `logo_png_len` होते हैं (प्राइवेट कॉन्स्टेंट्स, इसलिए इसे उसी मॉड्यूल में जनरेट करें जो उन्हें इस्तेमाल करता है)। `-w` के बिना सोर्स
stdout पर जाता है। एक फ़ाइल के लिए `$embed_file('logo.png')` कंपाइल टाइम पर वही करता है।

## बिल्ड की जाँच

`-check` एक बिल्ड फ़्लैग है: यह हर फ़ंक्शन को स्कैन, पार्स और जाँचता है, बिना
बाइनरी बनाए।

```bash
v -check .          # the whole project
v -check main.v     # one file
```

यह "क्या यह अब भी कंपाइल होता है" का तेज़ जवाब है, और यही एडिटर सेव पर चलाता है। यह उन एरर्स को नहीं पकड़ता जो सिर्फ़ C कंपाइलेशन या
लिंकिंग के दौरान आती हैं - उसके लिए असली बिल्ड चाहिए।

## क्रॉस-कंपाइलेशन

V एक ही मशीन से दूसरे ऑपरेटिंग सिस्टम और आर्किटेक्चर के लिए कोड कंपाइल कर सकता है:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[क्रॉस-कंपाइलेशन और डिप्लॉयमेंट](ch18-cross-compilation-and-deployment.md)
प्रोडक्शन बिल्ड्स और रिलीज़ पाइपलाइन कवर करता है।

