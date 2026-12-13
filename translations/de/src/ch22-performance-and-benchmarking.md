# Performance und Benchmarking

Optimieren Sie, was Sie gemessen haben, und hören Sie auf, wenn die Messung sagt, dass Sie aufhören können. Dieses Kapitel zeigt, wie man ein V-Programm misst, worauf die Zahlen üblicherweise hindeuten und welche Änderungen fast immer lohnen.

Zwei Regeln ziehen sich durch. Erstens: Ein schnelleres Programm muss noch dieselbe Antwort berechnen - jeder Benchmark hier behält seine Assertion. Zweitens: Eine Zahl aus einem Lauf ist Rauschen: Zeiten variieren mit der Maschine, dem Build und dem Wetter, das Buch verspricht Ihnen also nie eine bestimmte Beschleunigung, nur einen Weg, Ihre eigene zu finden.

## Die Grundlagen

### Ein Micro-Benchmark

Eine Stoppuhr, eine Schleife und genug Iterationen, dass das Rauschen des Timers verschwindet:

```v no_run
import time

fn sum_slice(s []int) int {
	mut total := 0
	for v in s {
		total += v
	}
	return total
}

fn bench(iters int) (i64, int) {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	mut sw := time.new_stopwatch()
	mut last := 0
	for _ in 0 .. iters {
		last = sum_slice(data)
	}
	elapsed := sw.elapsed().nanoseconds()
	return elapsed, last
}

fn main() {
	iters := 200000
	elapsed_ns, last := bench(iters)
	println('${iters} iterations in ${elapsed_ns} ns')
	println('${f64(elapsed_ns) / 200000.0:.1f} ns per call, result ${last}')
}
```

`time.new_stopwatch()` startet eine Uhr, und `sw.elapsed()` gibt eine `time.Duration` mit den Zugriffsmethoden `nanoseconds()`, `microseconds()` und `milliseconds()` zurück. Der Block ist `v no_run`, weil seine Ausgabe Timing-Daten sind - führen Sie ihn selbst aus, mehrmals.

Führen Sie ihn mehrmals aus und nehmen Sie die beste Zahl statt des Durchschnitts: Rauschen fügt nur Zeit hinzu, das Minimum ist also am nächsten an der Wahrheit.

### Der Build zählt mehr als der Code

Der größte einzelne Gewinn ist meist der Release-Build:

```bash
v -prod -o bench bench.v
```

Ein zweites, kleineres Stellrad ist der Garbage Collector, gewählt mit `-gc`. Der Standard ist Boehm in seinem Standardmodus; `v help build-c` listet die Varianten:

| Modus | Was die Hilfe sagt |
|---|---|
| (Standard) `-gc boehm` | Der Standard-Garbage-Collector |
| `-gc boehm_full` / `boehm_full_opt` | Vollständige Sammlung, optional optimiert |
| `-gc boehm_incr` / `boehm_incr_opt` | Inkrementell/generationell, optional optimiert |
| `-gc boehm_leak` | Leck-Erkennungsmodus, zum Debuggen |
| `-gc none` | Überhaupt kein Garbage Collector |

Vergleichen Sie die Zahlen, die Sie bekommen, in dieser Reihenfolge, bevor Sie eine Codezeile anfassen:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

### Eine Assertion behalten

Ein Benchmark, der die falsche Antwort schnell berechnet, ist wertlos. Jedes Beispiel, das zwei Implementierungen vergleicht, endet mit `assert`:

```v
import strings

fn main() {
	mut slow := ''
	mut fast := strings.new_builder(64)
	for i in 0 .. 100 {
		slow += '${i},'
		fast.write_string('${i},')
	}
	assert slow == fast.str()
	println('both produce ${slow.len} chars')
}
```
```output
both produce 290 chars
```

## Tiefer gehen

### Wohin die Zeit üblicherweise geht

Vier Dinge erklären die meisten langsamen Pfade in einem V-Programm:

1. **Allokation in einer Schleife.** Jedes `s += 'x'`, jedes Array-Literal in einer Schleife und die String-Interpolationen, vor denen der Compiler warnt, allokieren.
2. **Eine versehentlich übergebene Kopie.** Ein großes Struct, ohne `&` übergeben, wird bei jedem Aufruf kopiert.
3. **Eine Suche, die linear ist, aber ein Lookup sein könnte.** Ein Map-Schlüssel ist ein Hash-Lookup; ein Slice-Scan ist `O(n)`.
4. **Eine Collection, die bei jeder Verwendung neu gebaut wird.** Denselben Slice zweimal sortieren, dieselbe Datei neu parsen.

### Strings: `+=` versus `strings.Builder`

`slow += part` kann bei jeder Iteration einen neuen Puffer allokieren und den alten Inhalt kopieren. `strings.Builder` lässt stattdessen einen einzigen Puffer wachsen:

```v no_run
import strings
import time

fn main() {
	sw := time.new_stopwatch()
	mut slow := ''
	for i in 0 .. 20000 {
		slow += '${i},'
	}
	slow_time := sw.elapsed().nanoseconds()

	sw2 := time.new_stopwatch()
	mut b := strings.new_builder(64)
	for i in 0 .. 20000 {
		b.write_string('${i},')
	}
	fast := b.str()
	fast_time := sw2.elapsed().nanoseconds()

	println('+=      ${slow_time} ns')
	println('builder ${fast_time} ns')
	assert fast.len == slow.len
}
```

`strings.new_builder(cap)` nimmt eine Anfangskapazität, `write_string` hängt an, und `str()` gibt den fertigen String zurück. Dieselbe Form gilt für Arrays.

### Slices und Kapazität

Ein Array wächst durch Neuallokieren und Kopieren, wenn seine Kapazität erschöpft ist. Vorab zu reservieren macht aus vielen kleinen Neuallokationen eine einzige:

```v
fn main() {
	mut arr := []int{cap: 4}
	println('${arr.len} ${arr.cap}')
	for i in 0 .. 4 {
		arr << i
	}
	println('${arr.len} ${arr.cap}')
	arr << 4
	println('${arr.len} ${arr.cap}')
}
```
```output
0 4
4 4
5 8
```

`len` ist, wie viele Elemente gespeichert sind; `cap` ist, wie viele hineinpassen, bevor der Puffer wachsen muss. `[]T{cap: n}` reserviert, ohne `len` zu ändern. Verwenden Sie es, wenn die endgültige Größe bekannt ist - eine Liste mit 10 000 Datensätzen sollte 10 000 reservieren.

### Referenzen statt Kopien

Ein Struct von ein paar Dutzend Bytes ist billig zu kopieren; ein Struct, das ein Array, eine Map oder einen langen String hält, nicht. Eine Referenz zu übergeben hält den Aufruf billig, ohne Unveränderlichkeit aufzugeben:

```v
struct Report {
mut:
	lines []string
}

fn (mut r Report) add(line string) {
	r.lines << line
}

fn describe(r &Report) string {
	return '${r.lines.len} lines'
}

fn main() {
	mut r := Report{}
	for i in 0 .. 3 {
		r.add('line ${i}')
	}
	println(describe(&r))
	assert r.lines.len == 3
}
```
```output
3 lines
```

`&Report` ist schreibgeschützt: Der Aufgerufene kann den Wert des Aufrufers nicht ändern, die Kopie verschwindet also ohne das Veränderbarkeitsrisiko. Ein `mut`-Receiver ist die andere Hälfte - er wird ebenfalls per Referenz übergeben, deshalb kopiert `add` den Slice nicht bei jedem Aufruf.

### Zuerst der Algorithmus

Ein Map-Lookup ersetzt einen linearen Scan, wenn die Collection groß ist:

```v
fn find_linear(haystack []int, needle int) bool {
	for v in haystack {
		if v == needle {
			return true
		}
	}
	return false
}

fn find_map(haystack []int, needle int) bool {
	mut set := map[int]bool{}
	for v in haystack {
		set[v] = true
	}
	return needle in set
}

fn main() {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	println(find_linear(data, 8))
	println(find_map(data, 8))
	println(find_linear(data, 99))
	println(find_map(data, 99))
}
```
```output
true
true
false
false
```

Die Map-Version zahlt einmal für den Aufbau der Map und antwortet dann in konstanter Zeit; die lineare Version zahlt pro Abfrage. Für ein Lookup gewinnt der Scan, für viele Lookups die Map - genau die Art Entscheidung, die eine Messung statt eines Bauchgefühls klären sollte.

### Den Compiler helfen lassen

`-warn-about-allocs` warnt vor den Allokationen, die der Quellcode nicht zeigt: Array-Initialisierung, String-Interpolation, String-Verkettung, Casts zu Interfaces und lokale Variablen, die auf den Heap wandern, weil ihre Adresse entweicht:

```bash
v -warn-about-allocs main.v
```

Lesen Sie die Liste einmal vor einem Release; jede Warnung nennt eine Zeile und eine Art (`allocation (array initialization)`, `allocation (string interpolation)`), und viele davon sind harmlos. Der Punkt ist, die innerhalb von Schleifen zu sehen.

`-profile file.txt` schreibt nach dem Lauf des Programms ein Profil pro Funktion. Jede Zeile hat die Aufrufanzahl, die Gesamtzeit, den Durchschnitt pro Aufruf und den Funktionsnamen, nach Namen sortiert:

```bash
v -profile profile.txt main.v
```

Lesen Sie es nach Gesamtzeit, nicht nach Durchschnitt: Die Funktion, die insgesamt am meisten Zeit verbraucht hat, ist diejenige, für die sich Arbeit lohnt. Der Profiler ist nicht thread-sicher, betrachten Sie Profile nebenläufiger Programme also mit Skepsis. `-profile -` schreibt auf stdout, und `-profile-fns a,b` beschränkt den Bericht auf ausgewählte Funktionen und deren Aufgerufene.

### Attribute, die helfen - mit Vorsicht

Zwei Attribute sind wissenswert:

```v
@[inline]
fn add(a int, b int) int {
	return a + b
}

@[direct_array_access]
fn third(arr []int) int {
	return arr[2]
}
```

`@[inline]` bittet den Compiler, eine kleine Funktion zu inlinen. `@[direct_array_access]` schaltet die Bereichsprüfung innerhalb dieser Funktion ab, deshalb sollte sie nur Code enthalten, der nachweislich im Bereich bleibt. Das Flag `-no-bounds-checking` des Compilers tut dasselbe global, und der Hilfetext merkt an, dass die Auswirkung der Bereichsprüfung auf die Performance üblicherweise unter 3% liegt - das ist also ein letzter Ausweg nach dem Profiling, kein erster Schritt.

### Ehrlich benchmarken

- Wärmen Sie auf, dann messen Sie: Die ersten Iterationen zahlen für Caches und verzögertes Setup.
- Fixieren Sie die Eingabe; ein Benchmark, der seine Daten zwischen Läufen ändert, misst die Daten.
- Messen Sie die Arbeit, nicht das Setup: Starten Sie die Stoppuhr, nachdem die Eingabe gebaut ist.
- Vergleichen Sie denselben Build-Modus und dieselbe Maschine.
- Behalten Sie die Assertion im gemessenen Programm.
- Zeigt sich eine Änderung nicht außerhalb des Rauschens, ist sie nicht passiert.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Einen Debug-Build messen | Die Zahlen beschreiben die falsche Binary | `-prod`-Builds vergleichen |
| Ein Lauf, eine Zahl | Rauschen entscheidet den „Sieger" | Mehrfach laufen, das Beste nehmen |
| Setup im gemessenen Bereich | Das Parsen überdeckt den getesteten Code | Die Stoppuhr nach dem Setup starten |
| Benchmark ohne Assertion | Schnelle, falsche Antworten | Das Ergebnis `assert`en |
| `arr.len` als Kapazität verwenden | Neuallokationen, die Sie nicht erwartet haben | Mit `[]T{cap: n}` reservieren |
| Optimieren, bevor profiliert wurde | Zeit für kalten Code verschwendet | `-profile`, dann das Oben bearbeiten |
| `-prod` mit TinyCC | `tcc is not allowed with -prod` | gcc oder clang verwenden |
| `@[direct_array_access]` auf unsicherem Code | Zugriff außerhalb des Bereichs wird nicht mehr gefangen | Die Indizes selbst verifizieren |

## Referenz

| Element | Bedeutung |
|---|---|
| `time.new_stopwatch()` | Einen Timer starten |
| `sw.elapsed()` | Eine `time.Duration` |
| `d.nanoseconds()` / `milliseconds()` | Zugriffsmethoden der Dauer |
| `strings.new_builder(cap)` | Wachsender String-Puffer |
| `b.write_string(s)` / `b.str()` | Anhängen / fertigstellen |
| `[]T{cap: n}` | Array mit reservierter Kapazität |
| `-prod` | Release-Build |
| `-gc none` | Kein Garbage Collector |
| `-profile file.txt` | Profil pro Funktion |
| `-profile-fns a,b` | Profiling auf Funktionen beschränken |
| `-warn-about-allocs` | Warnen, wo der Code allokiert |
| `-no-bounds-checking` | Bereichsprüfungen global abschalten |
| `@[inline]` | Inlining vorschlagen |
| `@[direct_array_access]` | Keine Bereichsprüfungen in dieser Funktion |

## Übungen

1. Benchmarken Sie eine lineare Slice-Suche, dann dieselbe Aufgabe mit einer Map, und vergleichen Sie - ab welcher Eingabegröße gewinnt die Map?
2. Schreiben Sie eine `s += part`-Schleife mit `strings.Builder` um und bestätigen Sie mit einem `assert`, dass das Ergebnis identisch ist.
3. Führen Sie `v -profile out.txt` über ein Programm von Ihnen aus und nennen Sie die drei Funktionen mit der höchsten Gesamtzeit.
