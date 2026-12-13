# Kapitel 12: I/O-Projekt: Ein CLI-Tool bauen

Ein Kommandozeilenwerkzeug ist die kleinste nützliche Form eines echten Programms: Es liest Argumente, öffnet Dateien, behandelt Fehler, schreibt Ausgabe und gibt einen Exit-Code zurück, auf den die Shell reagieren kann. Dieses Kapitel baut eines - `wordcount`, einen kleinen Klon von `wc` - und übt damit alles aus den früheren Kapiteln auf einmal.

Das fertige Werkzeug zählt Zeilen, Wörter und Zeichen in Dateien oder auf der Standardeingabe, akzeptiert die Flags `-l`, `-w` und `-c`, macht weiter, wenn eine Datei fehlt, und endet mit einem Nicht-Null-Code, wenn etwas fehlschlug. Jeder Teil wird als vollständiges Programm gezeigt, Sie können also jedes ausführen, während Sie lesen.

## Was wir bauen

```
wordcount/
  v.mod
  main.v
```

Eine Datei reicht für ein Werkzeug dieser Größe. `main.v` enthält die Zähllogik, den Argumentparser und `fn main`; eine Testdatei kommt später daneben.

## Projekt-Setup

`v init` erzeugt die Moduldatei und eine Hello-World-`main.v`:

```bash
mkdir wordcount
cd wordcount
v init
```

Es schreibt eine `v.mod` mit dem Projektnamen und eine `main.v`, die `Hello World!` ausgibt. Von hier an ersetzen wir `main.v` durch unseren eigenen Code und führen ihn mit `v run .` aus.

## Die Grundlagen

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

### Schritt 3: Zeilen, Wörter und Zeichen zählen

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

### Schritt 4: viele Dateien und Fehler, die den Lauf nicht stoppen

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

### Schritt 5: stdin und Exit-Codes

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

### Schritt 6: Flags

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

### Schritt 7: das vollständige Werkzeug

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

## Den Zählcode testen

`assert` ist das ganze Test-Framework für eine kleine Funktion:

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

In einem Projekt lebt jede `test_`-Funktion in einer `_test.v`-Datei und `v test .` führt sie aus:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

Zwei Details zählen hier. Die Testdatei muss `module main` deklarieren, um in dieser V-Version Funktionen aus den Schwesterdateien zu sehen - ohne die Deklaration meldet `v test .` `unknown function: word_count`. Und eine Testdatei hat kein `fn main`; `v test` liefert den Runner.

```bash
v test .
```

## Tiefer gehen

**Bytes sind nicht Zeichen.** `text.len` zählt UTF-8-Bytes, `'héllo'` ist also 6 Bytes, aber 5 Zeichen. `len_utf8()` zählt Codepoints:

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

Für einen `wc -c`-Klon sind Bytes richtig; für „Zeichen" in einer UI verwenden Sie `len_utf8()`. Keines von beiden zählt Graphem-Cluster - ein Emoji mit Hautton-Modifikator ist mehrere Codepoints - deshalb gibt es `graphemes()`.

**Zeilenenden.** `split_into_lines()` akzeptiert `\n`, `\r\n` und `\r` und entfernt den Abschluss. `fields()` behandelt nur Leerzeichen, Tab und Zeilenumbruch als Whitespace, ein übrig gebliebenes `\r` bleibt also an einem Wort kleben. Normalisieren Sie früh.

**Eine große Datei streamen.** `os.read_file` lädt die ganze Datei in den Speicher. Für ein mehrere Gigabyte großes Log lesen Sie einen Puffer auf einmal:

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

`read` füllt den Puffer und gibt zurück, wie viele Bytes es gelesen hat; `0` bedeutet Dateiende. Dasselbe Programm kann Zeilen zählen, indem es den Puffer nach `\n` durchsucht, ohne je die ganze Datei zu halten.

**Zeilen lesen.** Wenn die Zeile die Einheit ist, ist `os.read_lines` die Kurzform - es entfernt die Zeilenabschlüsse:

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

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `text.split('\n').len` | Zählt eine Zeile zu viel, wenn die Datei mit einem Zeilenumbruch endet | `text.split_into_lines().len` |
| `text.split(' ').len` | Zählt leere Wörter bei wiederholten Leerzeichen, Tabs und Zeilenumbrüchen | `text.fields().len` |
| `os.read_file(path)` ohne Handler | Kompilierfehler: `os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | `or { ... }` oder `!` ergänzen |
| `fn main() !` | Kompilierfehler: `function main cannot return values` | Fehler in `main` behandeln oder die Logik in einen Helfer verschieben, der `!` zurückgibt |
| Code nach `exit()` | Warnung: unreachable code after a `@[noreturn]` call | Ihn löschen oder umstrukturieren |
| Fehlerbehandlung in `defer` | Kompilierfehler: error propagation not allowed inside `defer` blocks | Den Fehler dort behandeln: `os.rm(path) or {}` |
| Eine `_test.v`-Datei sieht eine Schwesterfunktion nicht | `v test` meldet `unknown function` | `module main` in beiden Dateien deklarieren oder den Code in ein benanntes Modul verschieben |

## Referenz

| API | Signatur (wie verwendet) | Hinweise |
|---|---|---|
| `os.args` | `[]string` | `[0]` ist die Executable |
| `os.read_file(path)` | `!string` | Ganze Datei in den Speicher |
| `os.read_lines(path)` | `![]string` | Abschlüsse entfernt |
| `os.write_file(path, text)` | `!` | Erzeugt oder leert |
| `os.open(path)` | `!File` | Für streamendes Lesen |
| `os.get_raw_stdin()` | `[]u8` | Bytes von der Standardeingabe |
| `os.input(prompt)` | `string` | Interaktive Zeile |
| `exit(code)` | noreturn | Exit-Status des Prozesses |
| `eprintln(s)` | - | Standardfehler |
| `text.split_into_lines()` | `[]string` | Behandelt `\n`, `\r\n`, `\r` |
| `text.fields()` | `[]string` | Teilt an jedem Whitespace |
| `text.len` / `text.len_utf8()` | `int` | Bytes / Codepoints |

## Übungen

1. Fügen Sie ein Flag `-L` hinzu, das nur die Länge der längsten Zeile ausgibt, mit `os.read_lines` und einer Schleife.
2. Lassen Sie `wordcount` vor der Summe eine Zeile pro Datei ausgeben, wie `a.txt: 2 5 24`, und behalten Sie die Gesamtsumme am Ende.
3. Geben Sie dem Werkzeug ein `--help`-Flag, das die Usage ausgibt und mit Code `0` endet, und lassen Sie ein falsches Flag mit Code `2` enden.

Als Nächstes wendet sich [Kapitel 13: Funktionale Merkmale](ch13-functional-features.md) der funktionalen Seite von V zu.
