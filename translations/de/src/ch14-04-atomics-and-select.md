# Atomics and select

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

## `select`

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
