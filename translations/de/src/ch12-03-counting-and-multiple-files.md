# Counting and Multiple Files

Die naive Version ist auf zwei interessante Arten falsch. `split('\n')` zählt eine Zeile zu viel für eine Datei, die mit einem Zeilenumbruch endet, und `split(' ')` behandelt jede Folge von zwei Leerzeichen als leeres Wort:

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

`split_into_lines()` teilt an Zeilenenden und erfindet keine leere letzte Zeile. `fields()` teilt an jeder Folge von Whitespace - Leerzeichen, Tabs, Zeilenumbrüchen. `len` auf einem String ist ein Feld: die Anzahl der Bytes.

Packen Sie die Zähler in ein Struct, damit der Rest des Programms sie als einen Wert weitergeben kann:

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

Das `replace` normalisiert Windows-Zeilenenden vor dem Zählen. Es ist nicht kosmetisch: `split_into_lines()` entfernt das `\r`, `fields()` aber nicht, eine CRLF-Datei würde also ein `\r` am Ende jedes Wortes kleben lassen.

## Schritt 4: viele Dateien und Fehler, die den Lauf nicht stoppen

Eine `for`-Schleife plus `continue` im `or`-Block ergibt das übliche CLI-Verhalten: die schlechte Datei melden, die guten behalten:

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

`exit(1)` wäre die Produktionswahl für den Fehler, aber mittendrin zu beenden würde die übrigen Dateien überspringen, also merkt sich das Werkzeug den Fehlschlag und beendet sich am Ende.

## Schritt 5: stdin und Exit-Codes

Ohne Dateiargumente liest ein Unix-Filter die Standardeingabe. `os.get_raw_stdin()` gibt die rohen Bytes zurück; `bytestr()` macht daraus einen String. Der Block ist `v no_run`, weil er auf das Ende der Eingabe wartet - führen Sie ihn mit einer Pipe aus, nicht interaktiv:

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

Pipelinien wie `echo 'one two' | wordcount` versorgen es. Beachten Sie, dass `get_raw_stdin` auf das Ende der Eingabe wartet - es ist für Pipes und Umleitungen gedacht, nicht für eine Eingabeaufforderung. Für eine interaktive Frage gibt es stattdessen `os.input('name? ')`.

Exit-Codes sind, wie ein CLI der Shell Erfolg meldet. `exit(0)` bedeutet Erfolg, jeder Nicht-Null-Wert bedeutet Fehlschlag, und die Shell sieht die Zahl: `exit(3)` in einem V-Programm macht `$LASTEXITCODE` (PowerShell) oder `$?` (sh) zu 3. Code nach `exit` ist unerreichbar, und der Compiler warnt davor.
