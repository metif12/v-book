# Eingaben lesen

### Schritt 1: die Argumente lesen

`os.args` ist die Argumentliste des Prozesses. Index `0` ist die Executable selbst, die Argumente des Benutzers beginnen also bei `1`:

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

Ohne Argumente ausgeführt erhalten Sie die Usage-Zeile. Als `wordcount notes.txt` ausgeführt ist `os.args[1]` gleich `notes.txt`.

### Schritt 2: eine Datei lesen

`os.read_file` gibt ein `!string` zurück: entweder den Inhalt der Datei oder einen Fehler. Sie müssen das Result behandeln - V weigert sich, einen Aufruf zu kompilieren, dessen Fehler ignoriert wird:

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

Der `or { ... }`-Block läuft nur bei einem Fehlschlag, und `err` ist darin der Fehlerwert. `panic(err)` stoppt das Programm und gibt die Meldung aus; ein echtes CLI gibt stattdessen eine freundliche Zeile aus und beendet sich, was Schritt 5 erledigt.
