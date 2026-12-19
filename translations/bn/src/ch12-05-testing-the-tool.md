# Testing the Tool

ছোট ফাংশনের জন্য `assert`-ই পুরো টেস্টিং ফ্রেমওয়ার্ক:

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

প্রজেক্টে প্রতিটি `test_` ফাংশন থাকে `_test.v` ফাইলে আর `v test .` সেগুলো চালায়:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

এখানে দুটি খুঁটিনাটি গুরুত্বপূর্ণ। এই V সংস্করণে পাশের ফাইলের ফাংশন দেখতে টেস্ট ফাইলকে `module main` ঘোষণা করতে হবে - ঘোষণা ছাড়া `v test .` রিপোর্ট করে `unknown function: word_count`। আর টেস্ট ফাইলে `fn main` থাকে না; রানার জোগায় `v test`।

```bash
v test .
```
