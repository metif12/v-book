# Kapitel 14: Nebenläufigkeit

Die meisten Programme verbringen ihre Zeit mit Warten: auf eine Festplatte, eine Netzwerkantwort oder eine lange Berechnung. Nebenläufigkeit lässt das Programm währenddessen etwas anderes tun. V gibt Ihnen drei Werkzeuge dafür:

- `go` startet eine Funktion im Hintergrund und vergisst sie.
- `spawn` startet eine Funktion im Hintergrund und gibt ein Handle zurück, auf das Sie warten können.
- Channels und das `sync`-Modul bewegen Werte zwischen den laufenden Teilen und schützen den Speicher, den sie teilen.

Dieses Kapitel beginnt mit den einfachen Formen und endet mit den Details, die entscheiden, ob ein nebenläufiges Programm korrekt ist oder nur Glück hat.

## Die Grundlagen

### Arbeit mit `go` starten

Setzen Sie `go` vor einen Funktionsaufruf, und der Aufruf läuft nebenläufig zum Rest des Programms:

```v
fn worker(id int) {
	println('worker ${id}')
}

fn main() {
	for i in 0 .. 3 {
		go worker(i)
	}
	println('main done')
}
```

`go` kehrt sofort zurück. Die Reihenfolge der Zeilen oben ist nicht fest, und das Programm kann sogar enden, bevor ein Worker etwas ausgibt. Das ist der Punkt einer Goroutine: Sie ist unabhängige Arbeit, kein Funktionsaufruf, auf den Sie sich verlassen können.

Ein `go`-Aufruf verwirft jeden Rückgabewert. Wenn Sie das Ergebnis brauchen, verwenden Sie `spawn`.

### Eine einzelne Aufgabe mit `spawn` verbinden

`spawn` startet die Funktion ebenfalls, gibt aber ein Thread-Handle zurück. `wait()` auf dem Handle blockiert, bis die Funktion fertig ist, und liefert ihren Rückgabewert:

```v
fn square(n int) int {
	return n * n
}

fn main() {
	t := spawn square(6)
	println(t.wait())
}
```
```output
36
```

`wait()` kann pro Handle nur einmal aufgerufen werden (ein zweiter Aufruf scheitert zur Laufzeit), und es ist, was aus einer Hintergrundaufgabe eine verbundene macht. Auch eine Closure funktioniert:

```v
fn main() {
	t := spawn fn () int {
		return 6 * 7
	}()
	println(t.wait())
}
```
```output
42
```

### Auf eine Gruppe mit `sync.WaitGroup` warten

Wenn mehrere Goroutines alle fertig sein müssen, bevor das Programm weiterläuft, verwenden Sie eine `sync.WaitGroup`. Fügen Sie dem Zähler eins hinzu, bevor Sie jede Aufgabe starten, markieren Sie sie als erledigt, wenn sie endet, und warten Sie, bis der Zähler null erreicht:

```v
import sync

fn worker(id int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	println('worker ${id} done')
}

fn main() {
	mut wg := sync.new_waitgroup()
	for i in 0 .. 3 {
		wg.add(1)
		go worker(i, mut wg)
	}
	wg.wait()
	println('all workers finished')
}
```

Das `defer` garantiert `done()` auch dann, wenn der Worker durch ein `return` früh zurückkehrt. `add` aufzurufen, nachdem `wait` begonnen hat, ist ein Bug: Das Warten kann zurückkehren, während die neue Aufgabe noch läuft.

### Channels

Ein Channel ist eine typisierte Röhre zwischen Goroutines. Senden verwendet `<-` links, Empfangen rechts:

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch <- 2
	println(<-ch)
	println(<-ch)
}
```
```output
1
2
```

`chan int{}` ist ungepuffert: Ein Senden blockiert, bis jemand empfängt. `chan int{cap: 2}` hat Platz für zwei Werte, die Sendevorgänge oben blockieren also nicht. Das ist der klassische Weg, Arbeit an eine andere Goroutine zu geben:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

Die Haupt-Goroutine blockiert auf `<-ch`, bis der Sender 42 hineinlegt.

### Einen Channel schließen

`close()` sagt, dass keine weiteren Werte gesendet werden. Ein Empfang von einem geschlossenen Channel liefert den Nullwert des Elements, und der `or`-Zweig sagt Ihnen, dass der Channel geschlossen wurde, statt dass ein echter Wert ankam:

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch <- 2
	ch.close()
	for {
		x := <-ch or { break }
		println(x)
	}
	println('channel closed')
}
```
```output
1
2
channel closed
```

Dieses `for` + `or { break }`-Muster ist der Weg, in V einen Channel zu leeren: Es gibt keine `for x in ch`-Form.

### Nicht blockierende Sends und Receives

`try_push` und `try_pop` blockieren nie. Sie geben ein Enum zurück: `.success`, wenn die Operation stattfand, `.not_ready`, wenn der Channel gerade keinen Wert annehmen oder liefern konnte:

```v
fn main() {
	ch := chan int{cap: 1}
	println(ch.try_push(7))
	println(ch.try_push(8))
	mut out := 0
	println(ch.try_pop(mut out))
	println(out)
}
```
```output
success
not_ready
success
7
```

### Gemeinsamen Zustand schützen

Zwei Goroutines, die dieselbe Variable ohne Koordination schreiben, erzeugen eine Data Race: Das Ergebnis hängt vom Timing ab. Ein `sync.Mutex` lässt den Codeabschnitt, der den Wert anfasst, für jeweils eine Goroutine laufen:

```v
import sync

struct Counter {
mut:
	mu    &sync.Mutex
	count int
}

fn (mut c Counter) add(n int) {
	c.mu.lock()
	c.count += n
	c.mu.unlock()
}

fn (c Counter) get() int {
	c.mu.lock()
	defer {
		c.mu.unlock()
	}
	return c.count
}

fn main() {
	mut c := &Counter{
		mu:    sync.new_mutex()
		count: 0
	}
	c.add(5)
	c.add(3)
	println(c.get())
}
```
```output
8
```

Halten Sie den gesperrten Abschnitt kurz: Alles darin, auch ein langsames `println`, lässt andere Goroutines warten.

Wenn viele Goroutines lesen und wenige schreiben, erlaubt `sync.RwMutex` Lesern, gleichzeitig zu laufen, während ein Schreiber exklusiven Zugriff bekommt:

```v
import sync

struct Cache {
mut:
	mu   &sync.RwMutex
	data map[string]int
}

fn (mut c Cache) set(key string, value int) {
	c.mu.lock()
	c.data[key] = value
	c.mu.unlock()
}

fn (c Cache) get(key string) int {
	c.mu.rlock()
	defer {
		c.mu.runlock()
	}
	return c.data[key]
}

fn main() {
	mut c := &Cache{
		mu:   sync.new_rwmutex()
		data: map[string]int{}
	}
	c.set('a', 1)
	c.set('b', 2)
	println(c.get('a'))
	println(c.get('b'))
}
```
```output
1
2
```

`sync.Once` ist das dritte Alltagsprimitiv: Es führt eine Funktion genau einmal aus, selbst wenn mehrere Goroutines sie aufrufen:

```v
import sync

fn main() {
	mut once := sync.new_once()
	once.do(fn () {
		println('runs once')
	})
	once.do(fn () {
		println('never printed')
	})
}
```
```output
runs once
```

`sync.arc` ist das Primitiv für gemeinsames Eigentum: Ein `Arc[T]` hält einen Heap-Wert am Leben, während mehrere Eigentümer Klone davon besitzen, und gibt ihn frei, wenn der letzte fallen gelassen wird. Der Zähler wird atomar aktualisiert, sodass Klone Goroutine-Grenzen überschreiten können:

```v ignore
import sync.arc

struct Config {
	name string
}

fn main() {
	shared := arc.new(Config{ name: 'server' })
	copy := shared.clone()
	println(copy.get().name)       // both handles see the same value
	println(shared.strong_count()) // 2
}
```

Es erfordert den Ownership-Modus (`v -ownership run main.v`): Mit verfolgtem Ownership weiß der Compiler, wann jeder Handle den Gültigkeitsbereich verlässt, und gibt ihn dann frei. Ein `Weak[T]` (`shared.downgrade()`, dann `weak.upgrade()`) kann die Allokation beobachten, ohne sie am Leben zu halten. Kapitel 18 behandelt den Ownership-Modus selbst.

### Shared-Variablen

V hat außerdem einen `shared`-Marker auf Sprachebene. Eine shared-Variable darf nur innerhalb von `lock`- (Schreiben) oder `rlock`-Blöcken (Lesen) angefasst werden, und der Compiler erzwingt das:

```v
fn main() {
	shared total := 0
	lock total {
		total += 1
	}
	rlock total {
		println(total)
	}
}
```
```output
1
```

Zugriff auf `total` außerhalb eines Lock-Blocks ist ein Kompilierfehler, keine Laufzeitüberraschung. Derselbe Marker funktioniert an Struct-Feldern:

```v
struct Account {
mut:
	balance shared i64
}

fn (mut a Account) deposit(n i64) {
	lock a.balance {
		a.balance += n
	}
}

fn (a Account) total() i64 {
	rlock a.balance {
		return a.balance
	}
}

fn main() {
	mut a := Account{}
	a.deposit(10)
	a.deposit(5)
	println(a.total())
}
```
```output
15
```

### Atomics

Für eine einzelne Ganzzahl oder einen Pointer ist ein Lock schwerer als nötig. `sync.stdatomic` bietet atomare Operationen, die über Goroutines hinweg sicher sind:

```v
import sync.stdatomic

fn main() {
	mut counter := stdatomic.new_atomic(u64(0))
	counter.add(1)
	counter.add(1)
	println(counter.load())
	println(counter.compare_and_swap(2, 10))
	println(counter.load())
}
```
```output
2
true
10
```

### `select`

`select` wartet auf mehrere Channel-Operationen gleichzeitig und führt den Zweig aus, der zuerst bereit ist. Ein Timeout-Zweig wird als Dauer geschrieben:

```v
import time

fn main() {
	ch := chan int{}
	select {
		x := <-ch {
			println('got ${x}')
		}
		50 * time.millisecond {
			println('timeout')
		}
	}
}
```
```output
timeout
```

`select` kann auch senden, und ein `else`-Zweig läuft, wenn nichts bereit ist:

```v
fn main() {
	a := chan int{cap: 1}
	b := chan string{}
	select {
		a <- 42 {
			println('sent ${<-a}')
		}
		x := <-b {
			println('got ${x}')
		}
		else {
			println('nothing ready')
		}
	}
}
```
```output
sent 42
```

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

[Kapitel 15: Veb Web Framework](ch15-veb-web-framework.md)
