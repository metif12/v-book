# Shared State and Locks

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

## Shared variables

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
