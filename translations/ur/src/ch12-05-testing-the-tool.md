# Testing the Tool

چھوٹے فنکشن کے لیے `assert` ہی پورا ٹیسٹ فریم ورک ہے:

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

پروجیکٹ میں ہر `test_` فنکشن ایک `_test.v` فائل میں رہتا ہے اور `v test .`
انہیں چلاتا ہے:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

یہاں دو تفصیلیں اہم ہیں۔ ٹیسٹ فائل کو `module main` اعلان کرنا ہوتا ہے تاکہ یہ اس V ورژن میں
ساتھ والی فائلوں کے فنکشنز دیکھ سکے - اعلان کے بغیر
`v test .` کہتا ہے `unknown function: word_count`۔ اور ٹیسٹ فائل میں کوئی
`fn main` نہیں ہوتا؛ `v test` رنر مہیا کرتا ہے۔

```bash
v test .
```
