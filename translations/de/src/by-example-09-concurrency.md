# Nebenläufigkeit

Goroutines, Channels und geteilter Zustand.
[Nebenläufigkeit](ch14-concurrency.md) enthält die vollständige Erklärung und
die Fallstricke.

## Eine Goroutine und ein Channel

Ein Channel synchronisiert die beiden, daher ist die Ausgabe deterministisch:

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

## spawn und wait

`spawn` behält den Rückgabewert; `wait()` holt ihn ab:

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

## Ein gepufferter Channel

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

## Geteilter Zustand und lock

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

`lock` nimmt eine Schreibsperre und `rlock` eine Lesesperre; der Compiler
lehnt es ab, einen `shared`-Wert außerhalb davon anzufassen.

## Weiter

Zurück zu [V anhand von Beispielen](by-example-01-hello-world.md), oder tiefer
in [Kapitel 14: Nebenläufigkeit](ch14-concurrency.md).
