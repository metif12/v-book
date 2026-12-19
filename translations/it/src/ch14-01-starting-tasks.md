# Starting Tasks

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

## Unire una singola attività con `spawn`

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

## Aspettare un gruppo con `sync.WaitGroup`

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
