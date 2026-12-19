# Testing the Tool

`assert` ist das ganze Test-Framework für eine kleine Funktion:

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

In einem Projekt lebt jede `test_`-Funktion in einer `_test.v`-Datei und `v test .` führt sie aus:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

Zwei Details zählen hier. Die Testdatei muss `module main` deklarieren, um in dieser V-Version Funktionen aus den Schwesterdateien zu sehen - ohne die Deklaration meldet `v test .` `unknown function: word_count`. Und eine Testdatei hat kein `fn main`; `v test` liefert den Runner.

```bash
v test .
```
