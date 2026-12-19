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

## In this chapter

- [The Project](ch12-01-the-project.md)
- [Reading Input](ch12-02-reading-input.md)
- [Counting and Multiple Files](ch12-03-counting-and-multiple-files.md)
- [Flags and the Complete Tool](ch12-04-flags-and-the-complete-tool.md)
- [Testing the Tool](ch12-05-testing-the-tool.md)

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
