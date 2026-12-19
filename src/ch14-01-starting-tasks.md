# Starting Tasks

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

## Joining a single task with `spawn`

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

## Waiting for a group with `sync.WaitGroup`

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
