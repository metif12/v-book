# Chapter 14: Concurrency

Most programs spend their time waiting: for a disk, a network answer, or a long
calculation. Concurrency lets the program do something else during that wait.
V gives you three tools for it:

- `go` starts a function in the background and forgets about it.
- `spawn` starts a function in the background and hands back a handle you can wait on.
- Channels and the `sync` module move values between the running pieces and
  protect the memory they share.

This chapter starts with the simple forms and ends with the details that decide
whether a concurrent program is correct or just lucky.


## In this chapter

- [Starting Tasks](ch14-01-starting-tasks.md)
- [Channels](ch14-02-channels.md)
- [Shared State and Locks](ch14-03-shared-state-and-locks.md)
- [Atomics and select](ch14-04-atomics-and-select.md)
- [Structured Concurrency](ch14-05-structured-concurrency.md)
- [Concurrency](ch14-06-by-example-concurrency.md)

## Going deeper

### What closing a channel really does

After `close()`, receives keep succeeding with the zero value until the buffer
is empty, then immediately return the zero value. The `or` branch is how you
detect that:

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

Sending on a closed channel is a runtime panic (`V panic: push on closed
channel`). When a sender may race with a closer, use the `or` form of the send:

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

`ch.closed` is a readable property, and `ch.len` reports how many values are
buffered.

`close()` can also take an error. Receivers see it in the `or` branch, which
turns a channel into a way to report why a producer stopped:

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

### Channel rules worth knowing

V channels are bidirectional. There are no send-only or receive-only channel
types, so this does not compile:

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

A channel is also not iterable. This is a compile error:

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

Use `for { x := <-ch or { break } }` instead. Channels can carry structs and
even function values:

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

### Closures capture explicitly

A closure must list every outer variable it uses in square brackets. The
compiler rejects an implicit capture:

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

The fix is `fn [msg] () {`. Inside a loop, capture the loop variable to get one
copy per iteration:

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

Capturing `i` in the list gives each closure its own copy, so the three
functions print `0 1 2`.

### `go`, `spawn`, and method receivers

`go` and `spawn` work on functions and on methods, but a method with a `mut`
value receiver cannot be started this way:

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

Use a reference receiver (`fn (c &Counter) read()`) or pass the data explicitly.
A `go` call also discards a return value silently; `spawn` is the form that keeps
it:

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

### The process ends with `main`

When `main` returns, the process exits, even if goroutines are still running:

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

This is why `WaitGroup.wait()` or `handle.wait()` matters: without a join, a
background task may be killed halfway through its work.

### Worker pool

Channels and a WaitGroup combine into the standard worker pool: producers send
jobs, workers consume them, and closing the job channel ends the workers.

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

The sum is always 55 (`1 + 4 + 9 + 16 + 25`), but which worker computes which
square is not fixed.

### Shared variables and closures

A `shared` variable cannot be captured into a closure and locked there: the
capture copies it, and the copy is not shared any more. The compiler says
`` `counter` must be declared as `shared` variable to be locked ``. Pass shared
data to a function declared with a `shared` parameter, or use a mutex-protected
struct for cross-goroutine work.

### The `goroutines` module

The standard library also ships a `goroutines` module, marked experimental in
its README. It describes a Go-style GMP scheduler (goroutines multiplexed over
OS threads), and `import goroutines` compiles alongside the ordinary `go`
syntax. Because it is experimental, the `go` and `spawn` forms shown in this
chapter are what to rely on.

### Finding races

On supported platforms, compile with `-race` to run under ThreadSanitizer:

```bash
v -race run main.v
```

Race builds report conflicting accesses with stack traces. They are slower and
use more memory, and they are not available on every target - `v -race` on
Windows reports the list of supported platforms. Use them in CI, not as your
default build.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Expecting `main` to wait for `go` | The process may exit before the goroutine runs | Use `sync.WaitGroup` or `spawn(...).wait()` |
| Touching shared data without a lock | A data race: results depend on timing | `sync.Mutex`, or `shared` + `lock`/`rlock` |
| Capturing a variable in a closure implicitly | Compile error: must be explicitly listed as inherited variable | Write `fn [x] () {` |
| `go c.inc()` on a `mut` value receiver | Compile error: non-reference mutable receiver | Use a `&T` receiver or pass values |
| `for x in ch` | Compile error: cannot index `chan T` | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | Compile error: channels are bidirectional | Use plain `chan T` |
| Sending on a closed channel without `or` | Runtime panic: push on closed channel | `ch <- v or { ... }` |
| Locking a copied `shared` variable | Compile error: the closure copy is not shared | Pass it as a `shared` parameter or use a mutex |

## Reference

| Operation | Meaning |
|---|---|
| `go f()` | Start `f` concurrently, discard its result |
| `t := spawn f()` | Start `f`, keep a handle |
| `t.wait()` | Block until done, return the result |
| `ch := chan T{}` | Unbuffered channel |
| `ch := chan T{cap: n}` | Buffered channel with room for `n` values |
| `ch <- v` | Send (blocks when full or unbuffered) |
| `x := <-ch` | Receive (blocks when empty) |
| `x := <-ch or { ... }` | Receive, with a branch for a closed channel |
| `ch <- v or { ... }` | Send, with a branch for a closed channel |
| `ch.close()` | No more sends |
| `ch.closed` / `ch.len` | Closed flag / buffered values |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | Non-blocking, return `.success` or `.not_ready` |
| `select { ... }` | First ready channel operation wins |
| `lock x { ... }` / `rlock x { ... }` | Exclusive / shared access to a `shared` variable |

| `sync` item | Use |
|---|---|
| `sync.WaitGroup` | Wait for a group of tasks |
| `sync.Mutex` | One writer at a time |
| `sync.RwMutex` | Many readers or one writer |
| `sync.Once` | Run a function exactly once |
| `sync.stdatomic` | Lock-free integer and pointer operations |

## Exercises

1. Start three goroutines that each print their id, join them with a
   `WaitGroup`, and print `done` afterwards.
2. Build a channel pipeline: one goroutine sends the numbers 1 to 10, a second
   squares them, and the main goroutine sums the results.
3. Write a `Counter` with a `sync.Mutex`, run 10 goroutines that each add 1 a
   thousand times, and check the final value is 10000. Then remove the lock and
   see whether the result is still 10000.

## Next

[Chapter 15: C Interop](ch15-c-interop.md)
