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

## In questo capitolo

- [Il progetto](ch12-01-the-project.md)
- [Leggere l'input](ch12-02-reading-input.md)
- [Contare e più file](ch12-03-counting-and-multiple-files.md)
- [Flag e lo strumento completo](ch12-04-flags-and-the-complete-tool.md)
- [Testare lo strumento](ch12-05-testing-the-tool.md)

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
