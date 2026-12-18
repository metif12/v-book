# Capitolo 14: Concorrenza

La maggior parte dei programmi passa il tempo aspettando: un disco, una risposta di rete, o un lungo
calcolo. La concorrenza permette al programma di fare qualcos'altro durante quell'attesa.
V ti dà tre strumenti per farlo:

- `go` avvia una funzione in background e se ne dimentica.
- `spawn` avvia una funzione in background e restituisce un handle su cui puoi aspettare.
- I canali e il modulo `sync` spostano valori tra i pezzi in esecuzione e
  proteggono la memoria che condividono.

Questo capitolo parte dalle forme semplici e finisce con i dettagli che decidono
se un programma concorrente è corretto o solo fortunato.

## Le basi

### Avviare lavoro con `go`

Metti `go` davanti a una chiamata di funzione e la chiamata gira in modo concorrente con il
resto del programma:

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

`go` ritorna subito. L'ordine delle righe sopra non è fisso, e il
programma può persino finire prima che un worker stampi qualcosa. È il punto di una
goroutine: è lavoro indipendente, non una chiamata di funzione su cui puoi contare.

Una chiamata `go` scarta qualsiasi valore di ritorno. Se ti serve il risultato, usa `spawn`.

### Unire una singola attività con `spawn`

`spawn` avvia anch'esso la funzione, ma restituisce un handle di thread. Chiamare `wait()`
sull'handle blocca finché la funzione non è finita e ti dà il suo valore di ritorno:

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

`wait()` si può chiamare solo una volta per handle (una seconda chiamata fallisce a runtime),
ed è ciò che trasforma un'attività in background in una unita. Anche una closure va bene:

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

### Aspettare un gruppo con `sync.WaitGroup`

Quando diverse goroutine devono tutte finire prima che il programma continui, usa un
`sync.WaitGroup`. Aggiungi uno al contatore prima di avviare ogni attività, marcalo fatto
quando l'attività termina, e aspetta che il contatore arrivi a zero:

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

Il `defer` garantisce `done()` anche se il worker ritorna prima con un
`return`. Chiamare `add` dopo che `wait` è partito è un bug: l'attesa
potrebbe ritornare mentre la nuova attività è ancora in esecuzione.

### Canali

Un canale è una pipe tipizzata tra goroutine. L'invio usa `<-` a sinistra,
la ricezione lo usa a destra:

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

`chan int{}` non ha buffer: un invio blocca finché qualcuno riceve. `chan int{cap: 2}`
ha spazio per due valori, quindi gli invii sopra non bloccano. È il modo classico
di passare lavoro a un'altra goroutine:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

La goroutine principale blocca su `<-ch` finché il sender non ci mette 42.

### Chiudere un canale

`close()` dice che non verranno inviati altri valori. Una ricezione da un canale chiuso
restituisce il valore zero dell'elemento, e il ramo `or` ti dice che il canale
si è chiuso invece di essere arrivato un valore vero:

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

Questo pattern `for` + `or { break }` è il modo di drenare un canale in V: non c'è
una forma `for x in ch`.

### Invii e ricezioni non bloccanti

`try_push` e `try_pop` non bloccano mai. Restituiscono un enum: `.success` quando
l'operazione è avvenuta, `.not_ready` quando il canale non poteva accettare o fornire
un valore in quel momento:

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

### Proteggere lo stato condiviso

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

### Variabili shared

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

### Atomiche

Per un singolo intero o puntatore, un lock è più pesante del necessario. `sync.stdatomic`
fornisce operazioni atomiche sicure tra goroutine:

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

`select` aspetta diverse operazioni su canali insieme ed esegue il ramo che è
pronto per primo. Un ramo di timeout si scrive come durata:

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

`select` può anche inviare, e un ramo `else` gira quando nulla è pronto:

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

## Approfondimento

### Cosa fa davvero chiudere un canale

Dopo `close()`, le ricezioni continuano a riuscire con il valore zero finché il buffer
non è vuoto, poi restituiscono subito il valore zero. Il ramo `or` è come te ne
accorgi:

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

Inviare su un canale chiuso è un panic a runtime (`V panic: push on closed
channel`). Quando un sender può correre con un closer, usa la forma `or` dell'invio:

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

`ch.closed` è una proprietà leggibile, e `ch.len` riporta quanti valori sono
bufferizzati.

`close()` può anche prendere un errore. I receiver lo vedono nel ramo `or`, il che
trasforma un canale in un modo di riportare perché un producer si è fermato:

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

### Regole sui canali da sapere

I canali di V sono bidirezionali. Non esistono tipi send-only o receive-only,
quindi questo non compila:

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

Un canale inoltre non è iterabile. Questo è un errore di compilazione:

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

Usa invece `for { x := <-ch or { break } }`. I canali possono trasportare struct e
persino valori di funzione:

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

### Le closure catturano esplicitamente

Una closure deve elencare tra parentesi quadre ogni variabile esterna che usa. Il
compilatore rifiuta una cattura implicita:

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

La correzione è `fn [msg] () {`. Dentro un ciclo, cattura la variabile del ciclo per ottenere una
copia per iterazione:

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

Catturare `i` nella lista dà a ogni closure la propria copia, quindi le tre
funzioni stampano `0 1 2`.

### `go`, `spawn` e i receiver dei metodi

`go` e `spawn` funzionano su funzioni e su metodi, ma un metodo con un receiver
valore `mut` non può essere avviato così:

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

Usa un receiver di riferimento (`fn (c &Counter) read()`) o passa i dati esplicitamente.
Una chiamata `go` scarta anche silenziosamente un valore di ritorno; `spawn` è la forma che lo
conserva:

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

### Il processo finisce con `main`

Quando `main` ritorna, il processo esce, anche se le goroutine sono ancora in esecuzione:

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

Ecco perché `WaitGroup.wait()` o `handle.wait()` contano: senza un join, un'attività
in background può essere uccisa a metà del suo lavoro.

### Worker pool

Canali e un WaitGroup si combinano nel classico worker pool: i producer inviano
job, i worker li consumano, e chiudere il canale dei job termina i worker.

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

La somma è sempre 55 (`1 + 4 + 9 + 16 + 25`), ma quale worker calcola quale
quadrato non è fisso.

### Variabili shared e closure

Una variabile `shared` non può essere catturata in una closure e bloccata lì: la
cattura la copia, e la copia non è più shared. Il compilatore dice
`` `counter` must be declared as `shared` variable to be locked ``. Passa i dati shared
a una funzione dichiarata con un parametro `shared`, o usa una struct protetta da mutex
per il lavoro tra goroutine.

### Il modulo `goroutines`

La libreria standard include anche un modulo `goroutines`, marcato sperimentale nel
suo README. Descrive uno scheduler GMP in stile Go (goroutine multiplexate su
thread del sistema operativo), e `import goroutines` compila accanto alla normale sintassi
`go`. Poiché è sperimentale, le forme `go` e `spawn` mostrate in questo capitolo sono ciò
su cui contare.

### Trovare le race

Sulle piattaforme supportate, compila con `-race` per girare sotto ThreadSanitizer:

```bash
v -race run main.v
```

Le build race riportano accessi in conflitto con stack trace. Sono più lente e
usano più memoria, e non sono disponibili su ogni target - `v -race` su
Windows riporta la lista delle piattaforme supportate. Usale in CI, non come build
predefinita.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Aspettarsi che `main` aspetti `go` | Il processo può uscire prima che la goroutine giri | Usa `sync.WaitGroup` o `spawn(...).wait()` |
| Toccare dati condivisi senza lock | Una data race: i risultati dipendono dal timing | `sync.Mutex`, o `shared` + `lock`/`rlock` |
| Catturare una variabile in una closure implicitamente | Errore di compilazione: deve essere elencata esplicitamente come variabile ereditata | Scrivi `fn [x] () {` |
| `go c.inc()` su un receiver valore `mut` | Errore di compilazione: receiver mutabile non di riferimento | Usa un receiver `&T` o passa valori |
| `for x in ch` | Errore di compilazione: cannot index `chan T` | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | Errore di compilazione: i canali sono bidirezionali | Usa il semplice `chan T` |
| Inviare su un canale chiuso senza `or` | Panic a runtime: push on closed channel | `ch <- v or { ... }` |
| Bloccare una variabile `shared` copiata | Errore di compilazione: la copia nella closure non è shared | Passala come parametro `shared` o usa un mutex |

## Riferimento

| Operazione | Significato |
|---|---|
| `go f()` | Avvia `f` in modo concorrente, scarta il risultato |
| `t := spawn f()` | Avvia `f`, conserva un handle |
| `t.wait()` | Blocca fino alla fine, restituisce il risultato |
| `ch := chan T{}` | Canale senza buffer |
| `ch := chan T{cap: n}` | Canale bufferizzato con spazio per `n` valori |
| `ch <- v` | Invia (blocca quando è pieno o senza buffer) |
| `x := <-ch` | Ricevi (blocca quando è vuoto) |
| `x := <-ch or { ... }` | Ricevi, con un ramo per canale chiuso |
| `ch <- v or { ... }` | Invia, con un ramo per canale chiuso |
| `ch.close()` | Nessun altro invio |
| `ch.closed` / `ch.len` | Flag chiuso / valori bufferizzati |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | Non bloccante, restituisce `.success` o `.not_ready` |
| `select { ... }` | Vince la prima operazione su canale pronta |
| `lock x { ... }` / `rlock x { ... }` | Accesso esclusivo / condiviso a una variabile `shared` |

| Elemento `sync` | Uso |
|---|---|
| `sync.WaitGroup` | Aspetta un gruppo di attività |
| `sync.Mutex` | Un scrittore alla volta |
| `sync.RwMutex` | Molti lettori o uno scrittore |
| `sync.Once` | Esegue una funzione esattamente una volta |
| `sync.stdatomic` | Operazioni atomiche su interi e puntatori |

## Esercizi

1. Avvia tre goroutine che ognuna stampa il proprio id, uniscile con un
   `WaitGroup`, e stampa `done` dopo.
2. Costruisci una pipeline di canali: una goroutine invia i numeri da 1 a 10, una seconda
   li eleva al quadrato, e la goroutine principale somma i risultati.
3. Scrivi un `Counter` con un `sync.Mutex`, esegui 10 goroutine che ognuna aggiunge 1
   mille volte, e controlla che il valore finale sia 10000. Poi rimuovi il lock e
   vedi se il risultato è ancora 10000.

## Avanti

[Capitolo 15: Framework Web Veb](ch15-veb-web-framework.md)
