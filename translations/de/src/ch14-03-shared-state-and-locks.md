# Gemeinsamer Zustand und Locks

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

## Shared-Variablen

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
