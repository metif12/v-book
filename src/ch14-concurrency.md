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

## The basics

### Starting work with `go`

Put `go` in front of a function call and the call runs concurrently with the
rest of the program:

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

`go` returns immediately. The order of the lines above is not fixed, and the
program may even finish before a worker prints anything. That is the point of a
goroutine: it is independent work, not a function call you can rely on.

A `go` call discards any return value. If you need the result, use `spawn`.

### Joining a single task with `spawn`

`spawn` starts the function too, but returns a thread handle. Calling `wait()`
on the handle blocks until the function is done and gives you its return value:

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

`wait()` can be called only once per handle (a second call fails at runtime),
and it is what turns a background task into a joined one. A closure works as
well:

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

### Waiting for a group with `sync.WaitGroup`

When several goroutines must all finish before the program continues, use a
`sync.WaitGroup`. Add one to the counter before starting each task, mark it done
when the task ends, and wait for the counter to reach zero:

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

The `defer` guarantees `done()` even if the worker returns early through a
`return`. Calling `add` after `wait` has started is a bug: the wait may return
while the new task is still running.

### Channels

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

### Closing a channel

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

### Non-blocking sends and receives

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

### Protecting shared state

Two goroutines that write the same variable without coordination produce a data
race: the result depends on timing. A `sync.Mutex` makes the section of code
that touches the value run for one goroutine at a time:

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

Keep the locked section short: everything inside it, including a slow
`println`, makes other goroutines wait.

When many goroutines read and few write, `sync.RwMutex` lets readers run at the
same time while a writer gets exclusive access:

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

`sync.Once` is the third everyday primitive: it runs a function exactly once,
even when several goroutines call it:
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

`sync.arc` is the shared-ownership primitive: an `Arc[T]` keeps one heap
value alive while several owners hold clones of it, and frees it when the last
one is dropped. The count is updated atomically, so clones can cross goroutine
boundaries:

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

It requires ownership mode (`v -ownership run main.v`): with ownership tracked,
the compiler knows when each handle leaves scope and drops it. A `Weak[T]`
(`shared.downgrade()`, then `weak.upgrade()`) can observe the allocation without
keeping it alive. Chapter 18 covers ownership mode itself.

### Shared variables

V also has a language-level `shared` marker. A shared variable can only be
touched inside `lock` (write) or `rlock` (read) blocks, and the compiler enforces
that:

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

Accessing `total` outside a lock block is a compile error, not a runtime
surprise. The same marker works on struct fields:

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

### Atomics

For one integer or pointer, a lock is heavier than necessary. `sync.stdatomic`
provides atomic operations that are safe across goroutines:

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

`select` waits on several channel operations at once and runs the branch that
is ready first. A timeout branch is written as a duration:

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

`select` can also send, and an `else` branch runs when nothing is ready:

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

### Structured concurrency with `sync.TaskGroup`

`spawn` starts one task. `sync.with_task_group` runs a group and joins every task before returning, keeping results in submission order regardless of completion order:

```v
import sync

fn main() {
	results := sync.with_task_group[int](fn (mut group sync.TaskGroup[int]) ! {
		for i in 0 .. 4 {
			id := i
			group.spawn(fn [id] () !int {
				return id * 10
			})!
		}
	})!
	println(results) // [0, 10, 20, 30]
}
```

A failing task cancels the group, and the first error is returned after every task has finished. Tasks observe cancellation through `group.context()` and `check_cancelled()!`; cancellation is cooperative, so a task that ignores it still runs to its end. For manual lifetime management, `sync.new_task_group[int]()` returns a group whose owner must call `wait()` on every path.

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

[Chapter 15: Veb Web Framework](ch15-veb-web-framework.md)
