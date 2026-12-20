# Kapitel 14: Nebenläufigkeit

Die meisten Programme verbringen ihre Zeit mit Warten: auf eine Festplatte, eine Netzwerkantwort oder eine lange Berechnung. Nebenläufigkeit lässt das Programm währenddessen etwas anderes tun. V gibt Ihnen drei Werkzeuge dafür:

- `go` startet eine Funktion im Hintergrund und vergisst sie.
- `spawn` startet eine Funktion im Hintergrund und gibt ein Handle zurück, auf das Sie warten können.
- Channels und das `sync`-Modul bewegen Werte zwischen den laufenden Teilen und schützen den Speicher, den sie teilen.

Dieses Kapitel beginnt mit den einfachen Formen und endet mit den Details, die entscheiden, ob ein nebenläufiges Programm korrekt ist oder nur Glück hat.


## In diesem Kapitel

- [Aufgaben starten](ch14-01-starting-tasks.md)
- [Channels](ch14-02-channels.md)
- [Gemeinsamer Zustand und Locks](ch14-03-shared-state-and-locks.md)
- [Atomics und select](ch14-04-atomics-and-select.md)
- [Strukturierte Nebenläufigkeit](ch14-05-structured-concurrency.md)
- [Nebenläufigkeit](ch14-06-by-example-concurrency.md)

## Tiefer gehen

### Was das Schließen eines Channels wirklich tut

Nach `close()` gelingen Empfänge weiterhin mit dem Nullwert, bis der Puffer leer ist, danach geben sie sofort den Nullwert zurück. Der `or`-Zweig ist, wie Sie das erkennen:

```v
fn main() {
	ch := chan int{cap: 1}
	ch.close()
	x := <-ch
	println('received ${x}')
	println('closed: ${ch.closed}')
}
```
```output
received 0
closed: true
```

Das Senden auf einem geschlossenen Channel ist ein Laufzeit-Panic (`V panic: push on closed channel`). Wenn ein Sender mit einem Schließer konkurrieren kann, verwenden Sie die `or`-Form des Sendens:

```v
fn main() {
	ch := chan int{cap: 1}
	ch.close()
	ch <- 1 or { println('send failed: ${err}') }
	println('still running')
}
```
```output
send failed: channel closed
still running
```

`ch.closed` ist eine lesbare Eigenschaft, und `ch.len` meldet, wie viele Werte gepuffert sind.

`close()` kann auch einen Fehler annehmen. Empfänger sehen ihn im `or`-Zweig, was einen Channel zu einem Weg macht, warum ein Produzent aufgehört hat:

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch.close(error('producer finished'))
	for {
		x := <-ch or {
			println('stopped: ${err}')
			break
		}
		println(x)
	}
}
```
```output
1
stopped: producer finished
```

### Channel-Regeln, die man kennen sollte

V-Channels sind bidirektional. Es gibt keine Sende- oder Empfangs-Channel-Typen, das kompiliert also nicht:

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

Ein Channel ist außerdem nicht iterierbar. Das ist ein Kompilierfehler:

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

Verwenden Sie stattdessen `for { x := <-ch or { break } }`. Channels können Structs und sogar Funktionswerte tragen:

```v
fn main() {
	ch := chan fn (){cap: 1}
	ch <- fn () {
		println('called from a channel')
	}
	f := <-ch
	f()
}
```
```output
called from a channel
```

### Closures erfassen explizit

Eine Closure muss jede äußere Variable, die sie verwendet, in eckigen Klammern aufführen. Der Compiler lehnt eine implizite Erfassung ab:

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

Die Lösung ist `fn [msg] () {`. Innerhalb einer Schleife erfassen Sie die Schleifenvariable, um eine Kopie pro Iteration zu bekommen:

```v
fn main() {
	mut fns := []fn ()
	for i in 0 .. 3 {
		fns << fn [i] () {
			println(i)
		}
	}
	for f in fns {
		f()
	}
}
```
```output
0
1
2
```

`i` in der Liste zu erfassen gibt jeder Closure ihre eigene Kopie, die drei Funktionen geben also `0 1 2` aus.

### `go`, `spawn` und Methoden-Receiver

`go` und `spawn` funktionieren auf Funktionen und auf Methoden, aber eine Methode mit einem `mut`-Wert-Receiver kann so nicht gestartet werden:

```v ignore
struct Counter {
mut:
	n int
}

fn (mut c Counter) inc() {
	c.n++
}

fn main() {
	mut c := Counter{}
	go c.inc() // error: method in `spawn` statement cannot have non-reference mutable receiver
}
```

Verwenden Sie einen Referenz-Receiver (`fn (c &Counter) read()`) oder übergeben Sie die Daten explizit. Ein `go`-Aufruf verwirft einen Rückgabewert außerdem stillschweigend; `spawn` ist die Form, die ihn behält:

```v
fn work() int {
	return 1
}

fn main() {
	go work() // the 1 is thrown away
	t := spawn work()
	println(t.wait())
}
```

### Der Prozess endet mit `main`

Wenn `main` zurückkehrt, endet der Prozess, selbst wenn Goroutines noch laufen:

```v
import time

fn main() {
	go fn () {
		time.sleep(5 * time.second)
		println('never printed')
	}()
	println('main returns now')
}
```

Deshalb zählen `WaitGroup.wait()` oder `handle.wait()`: Ohne ein Join kann eine Hintergrundaufgabe mitten in ihrer Arbeit beendet werden.

### Worker-Pool

Channels und eine WaitGroup verbinden sich zum Standard-Worker-Pool: Produzenten senden Jobs, Worker konsumieren sie, und das Schließen des Job-Channels beendet die Worker.

```v
import sync

fn worker(jobs chan int, results chan int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	for {
		job := <-jobs or { break }
		results <- job * job
	}
}

fn main() {
	jobs := chan int{cap: 10}
	results := chan int{cap: 10}
	mut wg := sync.new_waitgroup()
	for _ in 0 .. 3 {
		wg.add(1)
		go worker(jobs, results, mut wg)
	}
	for i in 1 .. 6 {
		jobs <- i
	}
	jobs.close()
	wg.wait()
	results.close()
	mut sum := 0
	for {
		r := <-results or { break }
		sum += r
	}
	println(sum)
}
```

Die Summe ist immer 55 (`1 + 4 + 9 + 16 + 25`), aber welcher Worker welches Quadrat berechnet, ist nicht fest.

### Shared-Variablen und Closures

Eine `shared`-Variable kann nicht in eine Closure erfasst und dort gelockt werden: Die Erfassung kopiert sie, und die Kopie ist nicht mehr shared. Der Compiler sagt `` `counter` must be declared as `shared` variable to be locked ``. Übergeben Sie shared-Daten an eine Funktion mit einem `shared`-Parameter oder verwenden Sie ein Mutex-geschütztes Struct für Arbeit zwischen Goroutines.

### Das Modul `goroutines`

Die Standardbibliothek bringt außerdem ein `goroutines`-Modul mit, das in seinem README als experimentell markiert ist. Es beschreibt einen GMP-Scheduler im Go-Stil (Goroutines über OS-Threads gemultiplext), und `import goroutines` kompiliert neben der gewöhnlichen `go`-Syntax. Weil es experimentell ist, sind die `go`- und `spawn`-Formen aus diesem Kapitel das, worauf man sich verlassen sollte.

### Races finden

Auf unterstützten Plattformen kompilieren Sie mit `-race`, um unter ThreadSanitizer zu laufen:

```bash
v -race run main.v
```

Race-Builds melden widersprüchliche Zugriffe mit Stack-Traces. Sie sind langsamer und verbrauchen mehr Speicher, und sie sind nicht auf jedem Ziel verfügbar - `v -race` unter Windows gibt die Liste der unterstützten Plattformen aus. Verwenden Sie sie in CI, nicht als Standard-Build.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Erwarten, dass `main` auf `go` wartet | Der Prozess kann enden, bevor die Goroutine läuft | `sync.WaitGroup` oder `spawn(...).wait()` verwenden |
| Gemeinsame Daten ohne Lock anfassen | Eine Data Race: Ergebnisse hängen vom Timing ab | `sync.Mutex`, oder `shared` + `lock`/`rlock` |
| Eine Variable implizit in einer Closure erfassen | Kompilierfehler: must be explicitly listed as inherited variable | `fn [x] () {` schreiben |
| `go c.inc()` auf einem `mut`-Wert-Receiver | Kompilierfehler: non-reference mutable receiver | Einen `&T`-Receiver verwenden oder Werte übergeben |
| `for x in ch` | Kompilierfehler: cannot index `chan T` | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | Kompilierfehler: Channels sind bidirektional | Einfaches `chan T` verwenden |
| Auf einem geschlossenen Channel ohne `or` senden | Laufzeit-Panic: push on closed channel | `ch <- v or { ... }` |
| Eine kopierte `shared`-Variable locken | Kompilierfehler: Die Closure-Kopie ist nicht shared | Als `shared`-Parameter übergeben oder ein Mutex verwenden |

## Referenz

| Operation | Bedeutung |
|---|---|
| `go f()` | `f` nebenläufig starten, sein Ergebnis verwerfen |
| `t := spawn f()` | `f` starten, ein Handle behalten |
| `t.wait()` | Bis zum Abschluss blockieren, das Ergebnis zurückgeben |
| `ch := chan T{}` | Ungepufferter Channel |
| `ch := chan T{cap: n}` | Gepufferter Channel mit Platz für `n` Werte |
| `ch <- v` | Senden (blockiert, wenn voll oder ungepuffert) |
| `x := <-ch` | Empfangen (blockiert, wenn leer) |
| `x := <-ch or { ... }` | Empfangen, mit einem Zweig für einen geschlossenen Channel |
| `ch <- v or { ... }` | Senden, mit einem Zweig für einen geschlossenen Channel |
| `ch.close()` | Keine weiteren Sends |
| `ch.closed` / `ch.len` | Geschlossen-Flag / gepufferte Werte |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | Nicht blockierend, geben `.success` oder `.not_ready` zurück |
| `select { ... }` | Die erste bereite Channel-Operation gewinnt |
| `lock x { ... }` / `rlock x { ... }` | Exklusiver / geteilter Zugriff auf eine `shared`-Variable |

| `sync`-Element | Verwendung |
|---|---|
| `sync.WaitGroup` | Auf eine Gruppe von Aufgaben warten |
| `sync.Mutex` | Ein Schreiber zur Zeit |
| `sync.RwMutex` | Viele Leser oder ein Schreiber |
| `sync.Once` | Eine Funktion genau einmal ausführen |
| `sync.stdatomic` | Lock-freie Ganzzahl- und Pointer-Operationen |

## Übungen

1. Starten Sie drei Goroutines, die jeweils ihre id ausgeben, verbinden Sie sie mit einer `WaitGroup` und geben Sie danach `done` aus.
2. Bauen Sie eine Channel-Pipeline: Eine Goroutine sendet die Zahlen 1 bis 10, eine zweite quadriert sie, und die Haupt-Goroutine summiert die Ergebnisse.
3. Schreiben Sie einen `Counter` mit einem `sync.Mutex`, lassen Sie 10 Goroutines laufen, die je tausendmal 1 addieren, und prüfen Sie, ob der Endwert 10000 ist. Entfernen Sie dann das Lock und sehen Sie, ob das Ergebnis noch 10000 ist.

## Weiter

[Kapitel 15: C-Interop](ch15-c-interop.md)
