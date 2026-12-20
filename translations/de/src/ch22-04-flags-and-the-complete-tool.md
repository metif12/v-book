# Flags und das vollständige Tool

Echte Werkzeuge lesen neben Pfaden auch Optionen. Ein `match` über jedes Argument reicht für ein kleines Werkzeug:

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

Die Standardbibliothek bringt außerdem ein `flag`-Modul für GNU-artige Parser mit; es lohnt sich, sobald die Optionsliste über eine Handvoll hinauswächst.

## Schritt 7: das vollständige Werkzeug

Alles zusammengesetzt - Argumente, Dateien oder stdin, Fehlermeldungen und ein Exit-Code:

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

Dieser Block ist als `v no_run` markiert, weil er stdin liest, wenn er ohne Argumente gestartet wird - in einer Testumgebung ausgeführt würde er ewig auf Eingabe warten. Er wird trotzdem von CI kompiliert, und Sie können ihn selbst ausführen:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` schreibt auf den Standardfehler, Fehlerzeilen vermischen sich also nie mit den Zählwerten auf der Standardausgabe - die Zählwerte bleiben pipebar.
