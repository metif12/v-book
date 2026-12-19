# Testing the Tool

`assert` هو إطار الاختبار كله لدالة صغيرة:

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

في مشروع، كل دالة `test_` تعيش في ملف `_test.v` ويشغّلها `v test .`:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

تفصيلان يهمان هنا. يجب أن يعلن ملف الاختبار `module main` ليرى
الدوال من الملفات الشقيقة في هذا الإصدار من V - وبدون التعريف
يبلّغ `v test .` عن `unknown function: word_count`. وملف الاختبار لا يحتوي
`fn main`؛ فـ `v test` يوفّر المشغّل.

```bash
v test .
```
