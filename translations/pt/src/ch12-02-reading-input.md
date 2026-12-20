# Ler a entrada

### Passo 1: ler os argumentos

`os.args` é a lista de argumentos do processo. O índice `0` é o próprio executável,
então os argumentos do usuário começam em `1`:

```v
import os

fn main() {
	if os.args.len < 2 {
		println('usage: wordcount <file>')
		return
	}
	println('counting ${os.args[1]}')
}
```
```output
usage: wordcount <file>
```

Rode sem argumentos e você recebe a linha de uso. Rode como
`wordcount notes.txt` e `os.args[1]` é `notes.txt`.

### Passo 2: ler um arquivo

`os.read_file` retorna um `!string`: ou o conteúdo do arquivo ou um erro.
Você precisa lidar com o result - V se recusa a compilar uma chamada cujo erro é
ignorado:

```v
import os

fn main() {
	path := 'sample.txt'
	os.write_file(path, 'the quick brown fox\njumps over the lazy dog\n') or { panic(err) }
	text := os.read_file(path) or { panic(err) }
	println(text)
}
```
```output
the quick brown fox
jumps over the lazy dog
```

O bloco `or { ... }` roda só na falha, e `err` é o valor de erro
dentro dele. `panic(err)` para o programa e imprime a mensagem; uma CLI de verdade
imprime uma linha amigável e sai, o que o passo 5 faz.
