# Counting and Multiple Files

A versão ingênua está errada de duas formas interessantes. `split('\n')` conta uma
linha a mais para um arquivo que termina com nova linha, e `split(' ')` trata toda
sequência de dois espaços como uma palavra vazia:

```v
fn main() {
	text := 'the quick brown fox\njumps over the lazy dog\n'
	println(text.split('\n').len)
	println(text.split_into_lines().len)
	println(text.split(' ').len)
	println(text.fields().len)
	println(text.len)
}
```
```output
3
2
8
9
44
```

`split_into_lines()` divide em finais de linha e não inventa uma última
linha vazia. `fields()` divide em qualquer sequência de espaço em branco - espaços, tabs, novas linhas.
`len` em uma string é um campo: o número de bytes.

Envolva os contadores em uma struct para o resto do programa poder passá-los
adiante como um valor:

```v
struct Stats {
mut:
	lines int
	words int
	chars int
}

fn count(text string) Stats {
	normalized := text.replace('\r\n', '\n')
	return Stats{
		lines: normalized.split_into_lines().len
		words: normalized.fields().len
		chars: text.len
	}
}

fn main() {
	s := count('one two\nthree\n')
	println('${s.lines} ${s.words} ${s.chars}')
}
```
```output
2 3 14
```

O `replace` normaliza finais de linha do Windows antes de contar. Não é
cosmético: `split_into_lines()` remove o `\r`, mas `fields()` não, então um
arquivo CRLF deixaria um `\r` grudado no fim de cada palavra.

## Passo 4: muitos arquivos, e erros que não param a execução

Um laço `for` mais `continue` no bloco `or` dá o comportamento usual de CLI:
reporte o arquivo ruim, mantenha os bons:

```v
import os

fn main() {
	os.write_file('a.txt', 'one two\nthree\n') or { panic(err) }
	for path in ['a.txt', 'missing.txt'] {
		text := os.read_file(path) or {
			println('cannot read ${path}')
			continue
		}
		println('${path}: ${text.len} bytes')
	}
}
```
```output
a.txt: 14 bytes
cannot read missing.txt
```

`exit(1)` seria a escolha de produção para o erro, mas sair no
meio pularia os arquivos restantes, então a ferramenta registra a falha e
sai no final.

## Passo 5: stdin e códigos de saída

Sem argumentos de arquivo, um filtro Unix lê a entrada padrão.
`os.get_raw_stdin()` retorna os bytes crus; `bytestr()` os transforma em
string. O bloco é `v no_run` porque ele espera a entrada terminar - rode-o
com um pipe, não interativamente:

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

Entrada por pipe como `echo 'one two' | wordcount` o alimenta. Note que
`get_raw_stdin` espera a entrada terminar - ele é feito para pipes e
redirecionamentos, não para um prompt. Para uma pergunta interativa, `os.input('name? ')`
existe no lugar.

Códigos de saída são como uma CLI reporta sucesso ao shell. `exit(0)` significa
sucesso, qualquer valor não-zero significa falha, e o shell vê o número:
`exit(3)` em um programa V faz `$LASTEXITCODE` (PowerShell) ou `$?` (sh) ser 3.
Código depois de `exit` é inalcançável, e o compilador avisa sobre isso.
