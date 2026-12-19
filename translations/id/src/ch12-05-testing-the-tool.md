# Testing the Tool

`assert` adalah seluruh framework testing untuk fungsi kecil:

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

Dalam proyek, setiap fungsi `test_` berada di file `_test.v` dan `v test .` menjalankannya:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

Dua detail penting di sini. File test harus mendeklarasikan `module main` untuk melihat fungsi dari file sebelahnya di versi V ini - tanpa deklarasi itu `v test .` melaporkan `unknown function: word_count`. Dan file test tidak punya `fn main`; `v test` menyediakan runner-nya.

```bash
v test .
```
