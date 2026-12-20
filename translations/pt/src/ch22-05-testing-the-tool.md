# Testar a ferramenta

`assert` é todo o framework de testes para uma função pequena:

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

Em um projeto, cada função `test_` vive em um arquivo `_test.v` e `v test .`
as executa:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

Dois detalhes importam aqui. O arquivo de teste precisa declarar `module main` para ver
funções dos arquivos irmãos nesta versão de V - sem a declaração
`v test .` reporta `unknown function: word_count`. E um arquivo de teste não tem
`fn main`; `v test` fornece o runner.

```bash
v test .
```
