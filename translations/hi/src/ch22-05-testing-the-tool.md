# टूल को टेस्ट करना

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
