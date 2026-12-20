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
