# अध्याय 19: टूलिंग

`v` कमांड सिर्फ़ कंपाइलर नहीं, एक टूलचेन है। यह अध्याय उन कमांडों को कवर करता है जिन तक आप असल में पहुँचेंगे, हर एक क्या करता है, और क्या प्रिंट करता है।

## मूल बातें

### v fmt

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

### v vet

शक़ भरे कोड निर्माणों की रिपोर्ट करता है। इसका सरोकार कंपाइलेशन नहीं, सही होना और शक्ल है, इसलिए इसे `v test` से पहले चलाएँ:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

यह स्पेस इंडेंटेशन जैसी स्टाइल की चूकें भी पकड़ता है, जिससे यह उस फ़ाइल पर एक सस्ती दूसरी नज़र बन जाता है जो अभी `v fmt` से नहीं गुज़री।

### v test

किसी डायरेक्टरी या फ़ाइल की `_test.v` फ़ाइलें चलाता है:

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_` फ़ंक्शन अपने आप कॉल होते हैं, और उनके अंदर `assert` फ़ेलियर को उसकी जगह के साथ दर्ज करता है।

#### कोई खास टेस्ट चलाना

`-run-only` एक ग्लोब पैटर्न लेता है, और सिर्फ़ मिलते `test_` फ़ंक्शन चलते हैं।
जिस फ़ाइल में कोई मिलता फ़ंक्शन न हो वह छोड़ दी जाती है:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

ग्लोब्स `*` और `?` सपोर्ट करते हैं - वे रेगुलर एक्सप्रेशन नहीं हैं। पैटर्न में एक टाइपो
किसी से नहीं मिलता, और V फिर भी सफलता बताता है, इसलिए कुल गिनती देखें।

#### और टेस्ट विकल्प

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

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

## गहराई में जाना

### कंपाइलर से कोड पढ़ना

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

### कवरेज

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

### कंपाइलर एरर छोटा करना

`v reduce` फ़ेल होते प्रोग्राम को सबसे छोटे उस सोर्स तक घटा देता है जो अब भी
एरर दोहराता है:

```bash
v reduce -m 'unknown function' bad.v
```

`-m` के बिना यह सिर्फ़ C कंपाइलेशन एरर खोजता है, इसलिए चेकर के एरर के लिए उसका टेक्स्ट देना पड़ता है। नतीजा मौजूदा फ़ोल्डर में `rpdc_<file>.v` में आता है।
इसे `v bug` के साथ जोड़ें, जो GitHub पर पहले से भरा इश्यू खोलता है, ताकि रिपोर्ट में आपकी बस संपादित होती फ़ाइल के बजाय
छोटा रिप्रोड्यूसर हो।

### प्रोजेक्ट हाइजीन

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

### फ़ाइलें एम्बेड करना

`v bin2v` मनचाही फ़ाइलों को V कॉन्स्टेंट्स में बदल देता है, ताकि प्रोग्राम अपनी
इमेजें और फ़ॉन्ट डिस्क से पढ़ने के बजाय साथ ले जा सके:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

बनी फ़ाइल में `logo_png` और `logo_png_len` होते हैं (प्राइवेट कॉन्स्टेंट्स, इसलिए इसे उसी मॉड्यूल में जनरेट करें जो उन्हें इस्तेमाल करता है)। `-w` के बिना सोर्स
stdout पर जाता है। एक फ़ाइल के लिए `$embed_file('logo.png')` कंपाइल टाइम पर वही करता है।

### समय नापना और दोहराना

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` तब जवाब है जब आप सोचें कि दो कमांडों में असल में कौन सस्ता है। `v repeat` एक कमांड कई बार चलाकर औसत और फैलाव बताता है,
`-w` वॉर्मअप रन, `-s` सीरीज़ और CI के लिए `-m`/`-f` रिग्रेशन सीमाओं के साथ।
`v retry` अनियमित नेटवर्क कॉल या व्यस्त पोर्ट के लिए है; `-r` और `-t` इसकी
सीमाएँ बदलते हैं, और कमांड से पहले `--` उसके अपने फ़्लैग V के पार्सर से बाहर रखता है।

### कोडिंग एजेंट्स से बात करना: v mcp

V एक Model Context Protocol सर्वर के साथ आता है जो खुद कंपाइलर को टूल्स के रूप में
उजागर करता है:

```bash
v mcp tools                     # what it offers, and exit
v mcp serve                     # serve over stdio
v mcp install opencode          # write the client configuration
```

ये टूल वे सवाल हल करते हैं जिनके जवाब सिर्फ़ कंपाइलर दे सकता है: कोई फ़ाइल क्या घोषित करती है
(`v_symbols`), कोई सिंबल कहाँ इस्तेमाल होता है (`v_references`), कोड टाइप-चेक होता है या नहीं
(`v_check`), किसी stdlib फ़ंक्शन का सिग्नेचर क्या है (`v_stdlib_doc`), साथ में
फ़ॉर्मेटर, रीनेम और गार्डेड-एडिट टूल्स। `v mcp serve --read-only` लिखने वाले टूल्स में से कुछ भी रजिस्टर नहीं करता, और `v mcp install --print` एंट्री बिना
लिखे दिखाता है। जिन क्लाइंट्स को यह जानता है: opencode, claude-code, cursor, vscode, zed और
gemini।

### कंपाइलर के साथ आने वाली स्किल्स

कंपाइलर एजेंट स्किल्स भी ले चलता है - आम कामों के लिए छोटे निर्देश सेट:

```bash
v skills list              # what is bundled and what is installed
v skills add v-tools       # install one for this project
v skills update            # refresh installed skills
v skills remove v-tools    # uninstall one
```

### बिल्ड की जाँच

`-check` एक बिल्ड फ़्लैग है: यह हर फ़ंक्शन को स्कैन, पार्स और जाँचता है, बिना
बाइनरी बनाए।

```bash
v -check .          # the whole project
v -check main.v     # one file
```

यह "क्या यह अब भी कंपाइल होता है" का तेज़ जवाब है, और यही एडिटर सेव पर चलाता है। यह उन एरर्स को नहीं पकड़ता जो सिर्फ़ C कंपाइलेशन या
लिंकिंग के दौरान आती हैं - उसके लिए असली बिल्ड चाहिए।

### क्रॉस-कंपाइलेशन

V एक ही मशीन से दूसरे ऑपरेटिंग सिस्टम और आर्किटेक्चर के लिए कोड कंपाइल कर सकता है:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[क्रॉस-कंपाइलेशन और डिप्लॉयमेंट](ch21-cross-compilation-and-deployment.md)
प्रोडक्शन बिल्ड्स और रिलीज़ पाइपलाइन कवर करता है।

### प्रोफ़ाइलिंग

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
[परफ़ॉर्मेंस और बेंचमार्किंग](ch22-performance-and-benchmarking.md) में वह पैटर्न है।

### निदान: v doctor और v env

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

### ताज़ा रहना: v up और v clean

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

## पैकेज और टूल्स

मॉड्यूल [VPM](https://vpm.url4e.com) से `~/.vmodules` में इंस्टॉल होते हैं:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

किसी प्रोजेक्ट के लिए हल की गई डिपेंडेंसीज़ `v.mod.lock` में दर्ज होती हैं, और
`v install --locked` उन्हें अलग तरह हल करने से इनकार करता है।

`v link` मौजूदा प्रोजेक्ट को `~/.vmodules` में सिमलिंक करता है, और इसी तरह आप एक मॉड्यूल विकसित भी करते हैं और इस्तेमाल भी। `v unlink` इसे उलट देता है।

`v tool NAME` नाम से टूल मॉड्यूल बिल्ड और रन करता है, जैसे कोई इम्पोर्ट उसे हल करता - याद रखने को कोई पाथ नहीं:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| `v fmt` चलाकर फ़ाइल बदलने की उम्मीद | फॉर्मेट किया सोर्स प्रिंट होता है | `v fmt -w` इस्तेमाल करें |
| `v fmt -c` को अकेला CI गेट बनाना | यह `-verify` से तेज़ पर कम सटीक है | CI में `-verify` इस्तेमाल करें |
| `-run-only` में टाइपो | कुछ नहीं मिलता, और V 0 टेस्ट के साथ सफलता बताता है | पैटर्न और कुल गिनती जाँचें |
| `v -check` से C एरर्स पकड़ने की उम्मीद | सिर्फ़ V कोड पार्स और जाँचा जाता है | असली बिल्ड भी करें |
| CI पाइपलाइन में `v up` | यह बिल्ड के नीचे कंपाइलर बदल देता है | वर्ज़न पिन करें |
| बग रिपोर्ट में `v doctor` को वैकल्पिक मानना | यह vlib/कंपाइलर बेमेल की चेतावनियाँ ले चलता है | इसे पूरा चिपकाएँ |
| स्क्रिप्ट में `v watch` चलाना | यह चलता रहता है और हर बदलाव पर दोबारा चलता है | इसे टर्मिनल में चलाएँ |
| कवरेज डायरेक्टरी दोबारा इस्तेमाल करना | काउंटर जुड़ते हैं, इसलिए रिपोर्ट पुरानी है | रनों के बीच उसे मिटाएँ |

## रेफरेंस

| कमांड | किसका जवाब |
|---|---|
| `v fmt` | क्या सोर्स फॉर्मेट है? (`-w`, `-diff`, `-l`, `-verify`, `-c`) |
| `v vet` | क्या कुछ शक़ भरा लगता है? (`-W`, `-F`, `-I`, `-r`, `-p`) |
| `v test` | क्या टेस्ट पास होते हैं? (`-run-only`, `-stats`, `VTEST_ONLY`) |
| `v doc` | यह मॉड्यूल क्या डॉक्युमेंट करता है? (`-all`, `-f`, `-o`, `-os cross`) |
| `v ast` | इस फ़ाइल की शक्ल क्या है? (`-p` से stdout पर JSON) |
| `v where` | यह सिंबल कहाँ घोषित है? (`-mod`, `-dir`, `-vis`) |
| `v mod why` | यह मॉड्यूल कौन इम्पोर्ट करता है? |
| `v reduce` | सबसे छोटा सोर्स जो अब भी फ़ेल होता है क्या है? |
| `v cover` | टेस्ट रन ने क्या चलाया? (`-H`, `--uncovered`, `--lcov`) |
| `v missdoc` | किन पब्लिक फ़ंक्शनों के पास डॉक कमेंट नहीं? (`-p`, `--verify`) |
| `v check-md` | इस Markdown के V ब्लॉक कंपाइल होते हैं? |
| `v bump` | `v.mod` का वर्ज़न आगे बढ़ाएँ (`--patch`, `--minor`, `--major`) |
| `v bin2v` | इन फ़ाइलों को V कॉन्स्टेंट्स के रूप में एम्बेड करें |
| `v time`, `v repeat`, `v retry` | कितना समय लगता है, और क्या यह अनियमित है? |
| `v mcp` | कोडिंग एजेंट इस कंपाइलर से कैसे बात करता है? (`serve`, `tools`, `install`) |
| `v skills` | यह कंपाइलर कौन सी एजेंट स्किल्स भेजता है? (`list`, `add`, `update`) |
| `v -check` | क्या V कोड अब भी कंपाइल होता है? |
| `v -profile` | प्रोग्राम अपना समय कहाँ बिताता है? |
| `v doctor`, `v env` | यह इंस्टॉलेशन क्या कर रही है? |
| `v up`, `v clean` | कंपाइलर अपडेट करें, बिल्ड का बचा कूड़ा हटाएँ |
| `v install`, `v list`, `v outdated`, `v update`, `v upgrade`, `v remove` | पैकेज मैनेजमेंट |
| `v link`, `v unlink` | लोकल चेकआउट को इंस्टॉल मॉड्यूल की तरह इस्तेमाल करें |
| `v tool` | टूल मॉड्यूल को नाम से चलाएँ |

## एक्सरसाइज़

1. किसी प्रोजेक्ट में `v fmt -l .` चलाएँ, सूचीबद्ध एक फ़ाइल को `-w` से फॉर्मेट करें, और पुष्टि करें कि वह सूची से गायब हो गई।
2. दो `test_` फ़ंक्शन जोड़ें, एक को फ़ेल कराएँ, और `-run-only` से सिर्फ़ दूसरा चलाएँ।
3. एक छोटा प्रोग्राम `-profile profile.txt` से कंपाइल करें, फिर रिपोर्ट को खास समय से सॉर्ट करें और सबसे धीमा फ़ंक्शन बताएँ।

## अगला

[अध्याय 20: फाइनल प्रोजेक्ट: वेब एप्लिकेशन](ch20-final-project.md)
