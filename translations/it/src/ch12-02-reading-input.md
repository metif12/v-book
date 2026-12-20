# Leggere l'input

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
