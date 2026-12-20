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


## In questo capitolo

- [Avviare i task](ch14-01-starting-tasks.md)
- [Canali](ch14-02-channels.md)
- [Stato condiviso e lock](ch14-03-shared-state-and-locks.md)
- [Atomici e select](ch14-04-atomics-and-select.md)
- [Concorrenza strutturata](ch14-05-structured-concurrency.md)
- [Concorrenza](ch14-06-by-example-concurrency.md)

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

[Capitolo 15: Interop con C](ch15-c-interop.md)
