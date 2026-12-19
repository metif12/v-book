# Counting and Multiple Files

La versione ingenua è sbagliata in due modi interessanti. `split('\n')` conta una
riga in più per un file che termina con un newline, e `split(' ')` tratta ogni
sequenza di due spazi come una parola vuota:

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

`split_into_lines()` divide sui terminatori di riga e non inventa un'ultima riga
vuota. `fields()` divide su qualsiasi sequenza di spazi bianchi - spazi, tab, newline.
`len` su una stringa è un campo: il numero di byte.

Avvolgi i contatori in una struct così il resto del programma può passarli
in giro come un unico valore:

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

Il `replace` normalizza i terminatori di riga di Windows prima di contare. Non è
cosmetico: `split_into_lines()` toglie il `\r`, ma `fields()` no, quindi un
file CRLF lascerebbe un `\r` attaccato alla fine di ogni parola.

## Passo 4: molti file, ed errori che non fermano l'esecuzione

Un ciclo `for` più `continue` nel blocco `or` dà il comportamento CLI usuale:
segnala il file sbagliato, tieni quelli buoni:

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

`exit(1)` sarebbe la scelta di produzione per l'errore, ma uscire in
mezzo salterebbe i file rimanenti, quindi lo strumento registra il fallimento ed
esce alla fine.

## Passo 5: stdin e codici di uscita

Senza argomenti file un filtro Unix legge lo standard input.
`os.get_raw_stdin()` restituisce i byte grezzi; `bytestr()` li trasforma in una
stringa. Il blocco è `v no_run` perché aspetta la fine dell'input - eseguilo
con una pipe, non interattivamente:

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

Input in pipe come `echo 'one two' | wordcount` lo alimenta. Nota che
`get_raw_stdin` aspetta la fine dell'input - è pensato per pipe e
redirect, non per un prompt. Per una domanda interattiva, esiste invece
`os.input('name? ')`.

I codici di uscita sono il modo in cui una CLI riporta il successo alla shell. `exit(0)` significa
successo, qualsiasi valore non zero significa fallimento, e la shell vede il numero:
`exit(3)` in un programma V rende `$LASTEXITCODE` (PowerShell) o `$?` (sh) uguale a 3.
Il codice dopo `exit` è irraggiungibile, e il compilatore lo avvisa.
