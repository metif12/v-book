# Writing a Test

टेस्ट उस फ़ाइल में रहता है जिसका नाम `_test.v` पर खत्म होता है, उस फ़ंक्शन में जिसका नाम
`test_` से शुरू होता है:

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

फ़ाइल चलाएँ, या डायरेक्टरी:

```bash
v math_test.v
v test .
```

`_test.v` फ़ाइल अपने अलग प्रोग्राम के रूप में कंपाइल होती है, इसलिए सामान्य बिल्ड पर इसका कोई
असर नहीं। `v test .` डायरेक्टरी ट्री में चलता है और उसके नीचे की हर
`_test.v` फ़ाइल चलाता है।

## Assert क्या प्रिंट करता है

`assert` जाँचता है कि उसका एक्सप्रेशन सच है, और फ़ेल होने पर प्रोग्राम रुक जाता है।
तुलना के दोनों तरफ़ की वैल्यूज़ प्रिंट होती हैं, इसलिए अनपेक्षित वैल्यू खुद अपना नाम बता देती है:

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

यह पास होता है। फ़ेल होता assert एक्सप्रेशन, दोनों वैल्यूज़ और आपका
संदेश रिपोर्ट करता है। `i = 1` के साथ `assert i < 1, 'assertion failed for i: ${i}'` के लिए:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

संदेश कोई भी स्ट्रिंग एक्सप्रेशन है, इसलिए वह लूप वेरिएबल इंटरपोलेट कर सकता है।
