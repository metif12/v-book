# Test Files and Running Tests

टेस्ट फ़ाइल आम तौर पर वही मॉड्यूल घोषित करती है जिसका कोड वह टेस्ट करती है, इसलिए वह
प्राइवेट फ़ंक्शन कॉल कर सकती है:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

पूरे सूट के आस-पास दो फ़ंक्शन चलते हैं: पहले टेस्ट से पहले `testsuite_begin` और आखिरी के बाद
`testsuite_end` - जहाँ साझा फ़िक्स्चर खोलते हैं और फिर बंद करते हैं।

टेस्ट फ़ंक्शन एरर लौटा सकता है। अगर एरर फ़ंक्शन से बाहर फैलता है, तो टेस्ट फ़ेल होता है,
जिससे एरर के टाइप पर असर्ट किए बिना फ़ेलियर पाथ टेस्ट करना संभव हो जाता है:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

आपकी `_test.v` फ़ाइलों के बगल का `testdata` नामक फ़ोल्डर टेस्ट
रनर अनदेखा कर देता है, इसलिए वह फ़िक्स्चर रख सकता है: पार्स करने के लिए टेक्स्ट फ़ाइलें, जान-बूझकर तोड़े गए
V सोर्स, और जो कुछ और टेस्ट को पढ़ना हो। `@VEXE` में
कंपाइलर का पाथ होता है, इसलिए टेस्ट उस टूलचेन को खोज सकता है जिसके नीचे वह चलता है:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## एक हिस्सा चलाना

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` ग्लोब पैटर्न की कॉमा से अलग सूची लेता है। बिना वाइल्डकार्ड के
पैटर्न टेस्ट नाम से ठीक-ठीक मिलता है; `test_add*` `test_add` और
`test_add_negative` दोनों से मिलता है। जिस `_test.v` फ़ाइल में कोई मिलता फ़ंक्शन न हो वह
पूरी तरह छोड़ दी जाती है।

`-stats` हर टेस्ट को नाम से, उसका समय, और उसने कितने असर्शन किए, बताता है:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```
