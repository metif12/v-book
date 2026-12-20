# Concorrenza

Goroutine, canali e stato condiviso. [Concorrenza](ch14-concurrency.md) ha
la spiegazione completa e le trappole.

## Una goroutine e un canale

Un canale sincronizza i due, quindi l'output è deterministico:

```v
fn worker(done chan bool) {
	println('worker done')
	done <- true
}

fn main() {
	done := chan bool{}
	go worker(done)
	_ := <-done
}
```
```output
worker done
```

## spawn e wait

`spawn` conserva il valore di ritorno; `wait()` lo raccoglie:

```v
fn square(n int) int {
	return n * n
}

fn main() {
	t := spawn square(7)
	println(t.wait())
}
```
```output
49
```

## Un canale bufferizzato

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

## Stato condiviso e lock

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

`lock` prende un lock di scrittura e `rlock` un lock di lettura; il compilatore rifiuta di toccare
un valore `shared` fuori da uno di essi.

## Avanti

Torna a [Capitolo 15: Interop con C](ch15-c-interop.md), o approfondisci
[Capitolo 14: Concorrenza](ch14-concurrency.md).
