# تست ابزار

`assert` برای یک تابع کوچک کل فریم‌ورک تست است:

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

در یک پروژه، هر تابع `test_` در فایلی `_test.v` زندگی می‌کند و `v test .` آن‌ها را اجرا می‌کند:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

دو جزئیات اینجا مهم است. فایل تست باید `module main` را اعلان کند تا توابع فایل‌های همسایه را در این نسخه V ببیند - بدون اعلان `v test .` گزارش می‌دهد `unknown function: word_count`. و فایل تست `fn main` ندارد؛ `v test` اجراکننده را تأمین می‌کند.

```bash
v test .
```
