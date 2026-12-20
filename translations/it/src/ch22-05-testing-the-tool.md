# Testare lo strumento

`assert` è l'intero framework di test per una piccola funzione:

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

In un progetto, ogni funzione `test_` vive in un file `_test.v` e `v test .`
le esegue:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

Due dettagli contano qui. Il file di test deve dichiarare `module main` per vedere
le funzioni dai file fratelli in questa versione di V - senza la dichiarazione
`v test .` riporta `unknown function: word_count`. E un file di test non ha
`fn main`; `v test` fornisce il runner.

```bash
v test .
```
