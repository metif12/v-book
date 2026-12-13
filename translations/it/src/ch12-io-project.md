# Capitolo 12: Progetto I/O: Costruire uno Strumento CLI

Uno strumento da riga di comando è la forma utile più piccola di un vero programma: legge
argomenti, apre file, gestisce errori, scrive output, e restituisce un codice di uscita
su cui la shell può agire. Questo capitolo ne costruisce uno - `wordcount`, un piccolo
clone di `wc` - e lo usa per esercitare tutto dai capitoli precedenti
in una volta.

Lo strumento finito conta righe, parole e caratteri in file o su standard
input, accetta i flag `-l`, `-w` e `-c`, continua quando un file
manca, ed esce con un codice non zero quando qualcosa è fallito. Ogni pezzo è mostrato come
programma completo, così puoi eseguire ciascuno mentre leggi.

## Cosa stiamo costruendo

```
wordcount/
  v.mod
  main.v
```

Un file basta per uno strumento di questa dimensione. `main.v` contiene la logica di conteggio,
il parser degli argomenti e `fn main`; un file di test gli sta accanto più tardi.

## Setup del progetto

`v init` crea il file del modulo e un `main.v` hello-world:

```bash
mkdir wordcount
cd wordcount
v init
```

Scrive un `v.mod` con il nome del progetto, e un `main.v` che stampa
`Hello World!`. Da qui in poi sostituiamo `main.v` con il nostro codice e lo eseguiamo
con `v run .`.

## Le basi

### Passo 1: leggere gli argomenti

`os.args` è la lista degli argomenti del processo. L'indice `0` è l'eseguibile stesso,
quindi gli argomenti dell'utente iniziano da `1`:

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

Esegui senza argomenti e ottieni la riga di uso. Esegui come
`wordcount notes.txt` e `os.args[1]` è `notes.txt`.

### Passo 2: leggere un file

`os.read_file` restituisce un `!string`: o il contenuto del file o un errore.
Devi gestire il result - V rifiuta di compilare una chiamata il cui errore è
ignorato:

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

Il blocco `or { ... }` gira solo al fallimento, e `err` è il valore dell'errore
al suo interno. `panic(err)` ferma il programma e stampa il messaggio; una vera CLI
stampa una riga amichevole ed esce invece, cosa che fa il passo 5.

### Passo 3: contare righe, parole e caratteri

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

### Passo 4: molti file, ed errori che non fermano l'esecuzione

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

### Passo 5: stdin e codici di uscita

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

### Passo 6: i flag

I veri strumenti leggono opzioni oltre ai percorsi. Un `match` su ogni argomento
basta per uno strumento piccolo:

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

La libreria standard include anche un modulo `flag` per parser in stile GNU; è
vale la pena usarlo quando la lista delle opzioni supera la manciata.

### Passo 7: lo strumento completo

Mettere insieme i pezzi - argomenti, file o stdin, segnalazione degli errori e
un codice di uscita:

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

Questo blocco è marcato `v no_run` perché legge stdin quando avviato senza
argomenti - eseguirlo in un harness di test aspetterebbe input per sempre. È
comunque compilato dalla CI, e puoi eseguirlo tu:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` scrive su standard error, così le righe di errore non si mescolano mai ai conteggi
su standard output - i conteggi restano incanalabili in pipe.

## Testare il codice di conteggio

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

## Approfondimento

**I byte non sono caratteri.** `text.len` conta i byte UTF-8, quindi `'héllo'` sono
6 byte ma 5 caratteri. `len_utf8()` conta i code point:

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

Per un clone di `wc -c` i byte sono corretti; per "caratteri" in una UI, usa
`len_utf8()`. Nessuno dei due conta i grapheme cluster - un emoji con un modificatore
di tono della pelle è più code point - ecco perché esiste `graphemes()`.

**Terminatori di riga.** `split_into_lines()` accetta `\n`, `\r\n` e `\r`, e
scarta il terminatore. `fields()` tratta come spazio bianco solo spazio, tab e newline, quindi un
`\r` vagante resta attaccato a una parola. Normalizza presto.

**Streaming di un file grande.** `os.read_file` carica l'intero file in memoria.
Per un log di diversi gigabyte, leggi un buffer alla volta:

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

`read` riempie il buffer e restituisce quanti byte ha letto; `0` significa fine del
file. Lo stesso programma può contare le righe scansionando il buffer per `\n`
senza mai tenere l'intero file.

**Leggere righe.** Quando l'unità è la riga, `os.read_lines` è la forma breve -
elimina i terminatori di riga:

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

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `text.split('\n').len` | Conta una riga in più quando il file termina con un newline | `text.split_into_lines().len` |
| `text.split(' ').len` | Conta parole vuote per spazi, tab e newline ripetuti | `text.fields().len` |
| `os.read_file(path)` senza gestore | Errore di compilazione: `os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | Aggiungi `or { ... }` o `!` |
| `fn main() !` | Errore di compilazione: `function main cannot return values` | Gestisci gli errori dentro `main`, o sposta la logica in un helper che restituisce `!` |
| Codice dopo `exit()` | Avviso: codice irraggiungibile dopo una chiamata `@[noreturn]` | Eliminalo, o ristruttura |
| Gestione degli errori in `defer` | Errore di compilazione: propagazione degli errori non permessa dentro blocchi `defer` | Gestisci lì l'errore: `os.rm(path) or {}` |
| Un file `_test.v` non vede una funzione fratello | `v test` riporta `unknown function` | Dichiara `module main` in entrambi i file, o sposta il codice in un modulo con nome |

## Riferimento

| API | Firma (come usata) | Note |
|---|---|---|
| `os.args` | `[]string` | `[0]` è l'eseguibile |
| `os.read_file(path)` | `!string` | Tutto il file in memoria |
| `os.read_lines(path)` | `![]string` | Terminatori eliminati |
| `os.write_file(path, text)` | `!` | Crea o tronca |
| `os.open(path)` | `!File` | Per letture in streaming |
| `os.get_raw_stdin()` | `[]u8` | Byte da standard input |
| `os.input(prompt)` | `string` | Riga interattiva |
| `exit(code)` | noreturn | Stato di uscita del processo |
| `eprintln(s)` | - | Standard error |
| `text.split_into_lines()` | `[]string` | Gestisce `\n`, `\r\n`, `\r` |
| `text.fields()` | `[]string` | Divide su qualsiasi spazio bianco |
| `text.len` / `text.len_utf8()` | `int` | Byte / code point |

## Esercizi

1. Aggiungi un flag `-L` che stampa solo la lunghezza della riga più lunga, usando
   `os.read_lines` e un ciclo.
2. Fai stampare a `wordcount` una riga per file prima del totale, come
   `a.txt: 2 5 24`, e tieni il totale generale alla fine.
3. Dai allo strumento un flag `--help` che stampa l'uso ed esce con codice
   `0`, e fai uscire con codice `2` un flag sbagliato.

Poi, [Capitolo 13: Funzionalità Funzionali](ch13-functional-features.md) passa al
lato funzionale di V.
