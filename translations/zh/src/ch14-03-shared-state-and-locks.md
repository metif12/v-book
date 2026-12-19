# Shared State and Locks

两个 goroutine 不加协调地写同一个变量，会产生数据
竞态：结果取决于时序。`sync.Mutex` 让触碰该值的代码段
一次只由一个 goroutine 运行：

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

保持加锁的代码段短小：其中的一切，包括一个缓慢的
`println`，都会让其他 goroutine 等待。

当许多 goroutine 读取而少数写入时，`sync.RwMutex` 让读者同时
运行，而写者获得独占访问：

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

`sync.Once` 是第三个日常原语：它精确运行一个函数一次，
即使多个 goroutine 同时调用：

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

`sync.arc` 是共享所有权的原语：`Arc[T]` 在多个所有者持有其克隆时让一个堆上的值
保持存活，并在最后一个所有者被丢弃时释放它。计数以原子方式更新，所以克隆可以
跨越 goroutine 边界：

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

它需要所有权模式（`v -ownership run main.v`）：在跟踪所有权时，
编译器知道每个句柄何时离开作用域并将其丢弃。`Weak[T]`
（先 `shared.downgrade()`，再 `weak.upgrade()`）可以观察该分配而不让它保持存活。
第 18 章会讲所有权模式本身。

## 共享变量

V 还有语言层面的 `shared` 标记。共享变量只能在
`lock`（写）或 `rlock`（读）块内触碰，编译器会强制执行
这一点：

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

在锁块之外访问 `total` 是编译错误，而不是运行时的
意外。同样的标记也适用于结构体字段：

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
