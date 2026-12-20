# Тестирование инструмента

`assert` - это весь фреймворк тестирования для небольшой функции:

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

В проекте каждая функция `test_` живёт в файле `_test.v`, и их запускает `v test .`:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

Здесь важны две детали. Файл тестов должен объявить `module main`, чтобы видеть
функции из соседних файлов в этой версии V - без объявления
`v test .` сообщает `unknown function: word_count`. И у файла тестов нет
`fn main`; среду запуска предоставляет `v test`.

```bash
v test .
```
