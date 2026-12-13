# Capítulo 12: Projeto de I/O: Construindo uma Ferramenta CLI

Uma ferramenta de linha de comando é a menor forma útil de um programa real: ela lê
argumentos, abre arquivos, trata erros, escreve saída, e retorna um código de saída
com o qual o shell pode agir. Este capítulo constrói uma - `wordcount`, um pequeno
clone de `wc` - e a usa para praticar tudo dos capítulos anteriores de
uma vez.

A ferramenta final conta linhas, palavras e caracteres em arquivos ou na entrada
padrão, aceita as flags `-l`, `-w` e `-c`, continua quando um arquivo
está ausente, e sai com código não-zero quando algo falhou. Cada peça é mostrada como
um programa completo, então você pode rodar cada uma enquanto lê.

## O que estamos construindo

```
wordcount/
  v.mod
  main.v
```

Um arquivo basta para uma ferramenta deste tamanho. `main.v` guarda a lógica de
contagem, o parser de argumentos e `fn main`; um arquivo de teste fica ao lado depois.

## Configuração do projeto

`v init` cria o arquivo de módulo e um `main.v` hello-world:

```bash
mkdir wordcount
cd wordcount
v init
```

Ele escreve um `v.mod` com o nome do projeto, e um `main.v` que imprime
`Hello World!`. Daqui em diante substituímos `main.v` pelo nosso próprio código e rodamos
com `v run .`.

## O básico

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

### Passo 3: contar linhas, palavras e caracteres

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

### Passo 4: muitos arquivos, e erros que não param a execução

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

### Passo 5: stdin e códigos de saída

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

### Passo 6: flags

Ferramentas reais leem opções além de caminhos. Um `match` sobre cada argumento é
suficiente para uma ferramenta pequena:

```v
struct Options {
mut:
	lines bool
	words bool
	chars bool
	files []string
}

fn parse(args []string) Options {
	mut o := Options{}
	for a in args {
		match a {
			'-l' { o.lines = true }
			'-w' { o.words = true }
			'-c' { o.chars = true }
			else { o.files << a }
		}
	}
	return o
}

fn main() {
	o := parse(['-l', 'a.txt', '-c'])
	println('${o.lines} ${o.words} ${o.chars} ${o.files}')
}
```
```output
true false true ['a.txt']
```

A biblioteca padrão também traz um módulo `flag` para parsers estilo GNU; vale
usar quando a lista de opções crescer além de um punhado.

### Passo 7: a ferramenta completa

Juntando as peças - argumentos, arquivos ou stdin, relato de erros e
um código de saída:

```v no_run
import os

struct Stats {
mut:
	lines int
	words int
	chars int
}

fn (mut s Stats) add(text string) {
	normalized := text.replace('\r\n', '\n')
	s.lines += normalized.split_into_lines().len
	s.words += normalized.fields().len
	s.chars += text.len
}

fn count_file(path string, mut total Stats) ! {
	text := os.read_file(path)!
	total.add(text)
}

fn main() {
	paths := os.args[1..]
	mut total := Stats{}
	if paths.len == 0 {
		total.add(os.get_raw_stdin().bytestr())
	} else {
		mut failed := false
		for path in paths {
			count_file(path, mut total) or {
				eprintln('wordcount: ${err}')
				failed = true
				continue
			}
		}
		if failed {
			exit(1)
		}
	}
	println('${total.lines} ${total.words} ${total.chars}')
}
```

Este bloco é marcado `v no_run` porque ele lê stdin quando iniciado sem
argumentos - executá-lo em um harness de teste esperaria entrada para sempre. Ele
ainda é compilado pela CI, e você pode rodá-lo:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` escreve na saída de erro, então linhas de erro nunca se misturam com as contagens
na saída padrão - as contagens continuam pipeáveis.

## Testando o código de contagem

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

## Aprofundando

**Bytes não são caracteres.** `text.len` conta bytes UTF-8, então `'héllo'` tem
6 bytes mas 5 caracteres. `len_utf8()` conta pontos de código:

```v
fn main() {
	s := 'héllo'
	println(s.len)
	println(s.len_utf8())
}
```
```output
6
5
```

Para um clone de `wc -c` bytes estão certos; para "caracteres" em uma UI, use
`len_utf8()`. Nenhum dos dois conta clusters de grafema - um emoji com um modificador
de tom de pele é vários pontos de código - é por isso que `graphemes()` existe.

**Finais de linha.** `split_into_lines()` aceita `\n`, `\r\n` e `\r`, e
descarta o terminador. `fields()` só trata espaço, tab e nova linha como
espaço em branco, então um `\r` perdido fica grudado a uma palavra. Normalize cedo.

**Transmitindo um arquivo grande.** `os.read_file` carrega o arquivo inteiro na memória.
Para um log de vários gigabytes, leia um buffer por vez:

```v
import os

fn main() {
	path := 'data.txt'
	os.write_file(path, 'abcdefghij') or { panic(err) }
	mut f := os.open(path) or { panic(err) }
	mut total := 0
	mut buf := []u8{len: 4}
	for {
		n := f.read(mut buf) or { break }
		if n == 0 {
			break
		}
		total += n
	}
	f.close()
	println(total)
}
```
```output
10
```

`read` preenche o buffer e retorna quantos bytes leu; `0` significa fim do
arquivo. O mesmo programa pode contar linhas varrendo o buffer em busca de `\n`
sem nunca guardar o arquivo inteiro.

**Lendo linhas.** Quando a linha é a unidade, `os.read_lines` é a forma
curta - ela remove os terminadores de linha:

```v
import os

fn main() {
	os.write_file('lines.txt', 'alpha\nbeta\n') or { panic(err) }
	lines := os.read_lines('lines.txt') or { panic(err) }
	println(lines.len)
	println(lines[0])
}
```
```output
2
alpha
```

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `text.split('\n').len` | Conta uma linha a mais quando o arquivo termina com nova linha | `text.split_into_lines().len` |
| `text.split(' ').len` | Conta palavras vazias para espaços repetidos, tabs e novas linhas | `text.fields().len` |
| `os.read_file(path)` sem handler | Erro de compilação: `os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | Adicione `or { ... }` ou `!` |
| `fn main() !` | Erro de compilação: `function main cannot return values` | Trate erros dentro de `main`, ou mova a lógica para um helper que retorna `!` |
| Código depois de `exit()` | Aviso: unreachable code after a `@[noreturn]` call | Apague, ou reestruture |
| Tratamento de erro em `defer` | Erro de compilação: error propagation not allowed inside `defer` blocks | Trate o erro ali: `os.rm(path) or {}` |
| Um arquivo `_test.v` não consegue ver uma função irmã | `v test` reporta `unknown function` | Declare `module main` nos dois arquivos, ou mova o código para um módulo nomeado |

## Referência

| API | Assinatura (como usada) | Notas |
|---|---|---|
| `os.args` | `[]string` | `[0]` é o executável |
| `os.read_file(path)` | `!string` | Arquivo inteiro na memória |
| `os.read_lines(path)` | `![]string` | Terminadores removidos |
| `os.write_file(path, text)` | `!` | Cria ou trunca |
| `os.open(path)` | `!File` | Para leituras em streaming |
| `os.get_raw_stdin()` | `[]u8` | Bytes da entrada padrão |
| `os.input(prompt)` | `string` | Linha interativa |
| `exit(code)` | noreturn | Status de saída do processo |
| `eprintln(s)` | - | Saída de erro |
| `text.split_into_lines()` | `[]string` | Trata `\n`, `\r\n`, `\r` |
| `text.fields()` | `[]string` | Divide em qualquer espaço em branco |
| `text.len` / `text.len_utf8()` | `int` | Bytes / pontos de código |

## Exercícios

1. Adicione uma flag `-L` que imprime só o comprimento da linha mais longa, usando
   `os.read_lines` e um laço.
2. Faça `wordcount` imprimir uma linha por arquivo antes do total, como
   `a.txt: 2 5 24`, e mantenha o total geral no final.
3. Dê à ferramenta uma flag `--help` que imprime o uso e sai com código
   `0`, e faça uma flag errada sair com código `2`.

Depois, [Capítulo 13: Recursos Funcionais](ch13-functional-features.md) volta ao
lado funcional de V.
