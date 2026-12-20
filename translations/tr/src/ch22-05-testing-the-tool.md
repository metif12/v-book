# Aracı test etmek

Küçük bir fonksiyon için `assert` tüm test çerçevesidir:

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

Bir projede her `test_` fonksiyonu bir `_test.v` dosyasında yaşar ve `v test .` onları çalıştırır:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

Burada iki ayrıntı önemlidir. Bu V sürümünde test dosyası, kardeş dosyalardaki fonksiyonları görmek için `module main` bildirmelidir - bildirim olmadan `v test .` `unknown function: word_count` bildirir. Ve bir test dosyasında `fn main` yoktur; çalıştırıcıyı `v test` sağlar.

```bash
v test .
```
