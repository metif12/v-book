# Flag e lo strumento completo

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

## Passo 7: lo strumento completo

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
