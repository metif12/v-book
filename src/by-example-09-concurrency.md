# Concurrency

Goroutines, channels and shared state. [Concurrency](ch14-concurrency.md) has
the full explanation and the traps.

## A goroutine and a channel

A channel synchronises the two, so the output is deterministic:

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

## spawn and wait

`spawn` keeps the return value; `wait()` collects it:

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

## A buffered channel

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

## Shared state and lock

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

`lock` takes a write lock and `rlock` a read lock; the compiler rejects touching
a `shared` value outside one.

## Next

Back to [V by Example](by-example-01-hello-world.md), or deeper into
[Chapter 14: Concurrency](ch14-concurrency.md).
