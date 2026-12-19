# Shared State and Locks

Due goroutine che scrivono la stessa variabile senza coordinamento producono una data
race: il risultato dipende dal timing. Un `sync.Mutex` fa sì che la sezione di codice
che tocca il valore giri per una goroutine alla volta:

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

Tieni corta la sezione bloccata: tutto ciò che c'è dentro, incluso un `println` lento,
fa aspettare le altre goroutine.

Quando molte goroutine leggono e poche scrivono, `sync.RwMutex` lascia correre i lettori
insieme mentre uno scrittore ottiene accesso esclusivo:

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

`sync.Once` è la terza primitiva quotidiana: esegue una funzione esattamente una volta,
anche quando diverse goroutine la chiamano:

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

`sync.arc` è la primitiva di proprietà condivisa: un `Arc[T]` mantiene vivo un valore
sull'heap finché diversi proprietari ne tengono cloni, e lo libera quando l'ultimo
viene rilasciato. Il conteggio è aggiornato atomicamente, quindi i cloni possono attraversare
i confini delle goroutine:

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

Richiede la modalità ownership (`v -ownership run main.v`): con l'ownership tracciata,
il compilatore sa quando ogni handle esce dallo scope e lo rilascia. Un `Weak[T]`
(`shared.downgrade()`, poi `weak.upgrade()`) può osservare l'allocazione senza
tenerla viva. Il capitolo 18 copre la modalità ownership stessa.

## Variabili shared

V ha anche un marcatore `shared` a livello di linguaggio. Una variabile shared si può
toccare solo dentro blocchi `lock` (scrittura) o `rlock` (lettura), e il compilatore
lo impone:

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

Accedere a `total` fuori da un blocco lock è un errore di compilazione, non una sorpresa
a runtime. Lo stesso marcatore funziona sui campi delle struct:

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
