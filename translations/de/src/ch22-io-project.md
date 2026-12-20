# Kapitel 22: I/O-Projekt: Ein CLI-Tool bauen

Ein Kommandozeilenwerkzeug ist die kleinste nützliche Form eines echten Programms: Es liest Argumente, öffnet Dateien, behandelt Fehler, schreibt Ausgabe und gibt einen Exit-Code zurück, auf den die Shell reagieren kann. Dieses Kapitel baut eines - `wordcount`, einen kleinen Klon von `wc` - und übt damit alles aus den früheren Kapiteln auf einmal.

Das fertige Werkzeug zählt Zeilen, Wörter und Zeichen in Dateien oder auf der Standardeingabe, akzeptiert die Flags `-l`, `-w` und `-c`, macht weiter, wenn eine Datei fehlt, und endet mit einem Nicht-Null-Code, wenn etwas fehlschlug. Jeder Teil wird als vollständiges Programm gezeigt, Sie können also jedes ausführen, während Sie lesen.

## In diesem Kapitel

- [Das Projekt](ch22-01-the-project.md)
- [Eingaben lesen](ch22-02-reading-input.md)
- [Zählen und mehrere Dateien](ch22-03-counting-and-multiple-files.md)
- [Flags und das vollständige Tool](ch22-04-flags-and-the-complete-tool.md)
- [Das Tool testen](ch22-05-testing-the-tool.md)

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

Als Nächstes wendet sich [Kapitel 11: Funktionale Merkmale](ch11-functional-features.md) der funktionalen Seite von V zu.
