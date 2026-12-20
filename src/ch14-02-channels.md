# Channels

A channel is a typed pipe between goroutines. Sending uses `<-` on the left,
receiving uses it on the right:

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

`chan int{}` is unbuffered: a send blocks until someone receives. `chan int{cap: 2}`
has room for two values, so the sends above do not block. This is the classic
way to hand work to another goroutine:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

The main goroutine blocks on `<-ch` until the sender puts 42 in.

## Closing a channel

`close()` says that no more values will be sent. A receive from a closed channel
returns the element's zero value, and the `or` branch tells you that the channel
closed instead of a real value arriving:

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

This `for` + `or { break }` pattern is the way to drain a channel in V: there is
no `for x in ch` form.

## Non-blocking sends and receives

`try_push` and `try_pop` never block. They return an enum: `.success` when the
operation happened, `.not_ready` when the channel could not accept or supply a
value right now:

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

## A worker pool

Two goroutines reading from one channel form a worker pool: each job goes to
whichever worker is free, and the results come back on a second channel. When
the jobs channel closes, the `or { break }` receive ends both workers:

```v
fn worker(jobs chan int, results chan int) {
	for {
		job := <-jobs or { break }
		results <- job * job
	}
}

fn main() {
	jobs := chan int{cap: 4}
	results := chan int{cap: 4}
	for _ in 0 .. 2 {
		go worker(jobs, results)
	}
	for j in 0 .. 4 {
		jobs <- j
	}
	jobs.close()
	mut squares := []int{}
	for _ in 0 .. 4 {
		squares << <-results
	}
	squares.sort()
	println(squares)
}
```
```output
[0, 1, 4, 9]
```

Which worker handles which job varies between runs, so the results are sorted
before printing. The count is what is fixed: every job is handled exactly once.
