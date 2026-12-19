# 第 14 章：并发

大多数程序把时间花在等待上：等磁盘、等网络回答，或等一个漫长的
计算。并发让程序在等待期间去做别的事情。V 为此给你三件工具：

- `go` 在后台启动一个函数，然后把它忘掉。
- `spawn` 在后台启动一个函数，并交回一个你可以等待的句柄。
- Channel 和 `sync` 模块在运行中的部件之间传递值，并
  保护它们共享的内存。

本章从简单的形式开始，以决定一个并发程序是正确的还是仅仅
侥幸的细节结束。


## In this chapter

- [Starting Tasks](ch14-01-starting-tasks.md)
- [Channels](ch14-02-channels.md)
- [Shared State and Locks](ch14-03-shared-state-and-locks.md)
- [Atomics and select](ch14-04-atomics-and-select.md)
- [Structured Concurrency](ch14-05-structured-concurrency.md)

## 深入

### 关闭 channel 到底做了什么

`close()` 之后，接收会一直成功并得到零值，直到缓冲区
为空，然后立即返回零值。`or` 分支就是检测这一点的
方式：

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

向已关闭的 channel 发送是运行时 panic（`V panic: push on closed
channel`）。当发送者可能与关闭者竞争时，请使用发送的 `or` 形式：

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

`ch.closed` 是可读的属性，`ch.len` 报告缓冲区中有多少个值。

`close()` 也可以接受一个错误。接收者在 `or` 分支中看到它，这把
channel 变成报告生产者为何停止的方式：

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

### 值得了解的 channel 规则

V 的 channel 是双向的。没有只发送或只接收的 channel
类型，所以下面这段无法编译：

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

channel 也不可迭代。下面是编译错误：

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

请改用 `for { x := <-ch or { break } }`。channel 可以携带结构体，甚至
函数值：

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

### 闭包显式捕获

闭包必须在方括号中列出它使用的每个外部变量。编译器
拒绝隐式捕获：

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

修复方法是 `fn [msg] () {`。在循环中，捕获循环变量以让每次迭代得到
一份副本：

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

在列表中捕获 `i` 让每个闭包拥有自己的副本，所以这三个
函数打印 `0 1 2`。

### `go`、`spawn` 与方法接收者

`go` 和 `spawn` 可用于函数和方法，但带 `mut`
值接收者的方法不能以这种方式启动：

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

请使用引用接收者（`fn (c &Counter) read()`）或显式传递数据。
`go` 调用还会静默丢弃返回值；`spawn` 是保留它的形式：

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

### 进程随 `main` 结束

当 `main` 返回时，进程就退出，即使 goroutine 仍在运行：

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

这就是为什么 `WaitGroup.wait()` 或 `handle.wait()` 很重要：没有汇合，
后台任务可能在工作中途被杀死。

### Worker 池

Channel 和 WaitGroup 组合成标准的 worker 池：生产者发送
任务，worker 消费它们，关闭任务 channel 就结束 worker。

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

总和总是 55（`1 + 4 + 9 + 16 + 25`），但哪个 worker 计算哪个
平方并不固定。

### 共享变量与闭包

`shared` 变量不能被捕获进闭包并在那里加锁：捕获会复制它，
而副本不再是共享的。编译器会说
`` `counter` must be declared as `shared` variable to be locked ``。请把共享
数据传给声明了 `shared` 参数的函数，或使用受互斥锁保护的
结构体来做跨 goroutine 的工作。

### `goroutines` 模块

标准库还自带一个 `goroutines` 模块，其 README 中标记为实验性。
它描述了一种 Go 风格的 GMP 调度器（goroutine 多路复用到
操作系统线程上），`import goroutines` 可以与普通的 `go`
语法一起编译。由于它是实验性的，本章展示的 `go` 和 `spawn` 形式才是
应当依赖的东西。

### 发现竞态

在受支持的平台上，用 `-race` 编译以在 ThreadSanitizer 下运行：

```bash
v -race run main.v
```

竞态构建会带栈追踪报告冲突的访问。它们更慢、
占用更多内存，而且并非每个目标都可用——在
Windows 上运行 `v -race` 会报告受支持平台的列表。请在 CI 中使用它们，
而不是作为默认构建。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 期望 `main` 等待 `go` | 进程可能在 goroutine 运行前就退出 | 使用 `sync.WaitGroup` 或 `spawn(...).wait()` |
| 不加锁触碰共享数据 | 数据竞态：结果取决于时序 | `sync.Mutex`，或 `shared` + `lock`/`rlock` |
| 在闭包中隐式捕获变量 | 编译错误：必须显式列为继承变量 | 写 `fn [x] () {` |
| 对 `mut` 值接收者写 `go c.inc()` | 编译错误：非引用可变接收者 | 使用 `&T` 接收者或传值 |
| `for x in ch` | 编译错误：不能索引 `chan T` | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | 编译错误：channel 是双向的 | 使用普通的 `chan T` |
| 不加 `or` 向已关闭的 channel 发送 | 运行时 panic：push on closed channel | `ch <- v or { ... }` |
| 锁定被复制的 `shared` 变量 | 编译错误：闭包副本不再是共享的 | 把它作为 `shared` 参数传递或使用互斥锁 |

## 参考

| 操作 | 含义 |
|---|---|
| `go f()` | 并发启动 `f`，丢弃其结果 |
| `t := spawn f()` | 启动 `f`，保留一个句柄 |
| `t.wait()` | 阻塞直到完成，返回结果 |
| `ch := chan T{}` | 无缓冲 channel |
| `ch := chan T{cap: n}` | 可容纳 `n` 个值的有缓冲 channel |
| `ch <- v` | 发送（满或无缓冲时阻塞） |
| `x := <-ch` | 接收（空时阻塞） |
| `x := <-ch or { ... }` | 接收，并为已关闭的 channel 提供分支 |
| `ch <- v or { ... }` | 发送，并为已关闭的 channel 提供分支 |
| `ch.close()` | 不再发送 |
| `ch.closed` / `ch.len` | 关闭标志 / 缓冲的值 |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | 非阻塞，返回 `.success` 或 `.not_ready` |
| `select { ... }` | 最先就绪的 channel 操作胜出 |
| `lock x { ... }` / `rlock x { ... }` | 对 `shared` 变量的独占 / 共享访问 |

| `sync` 条目 | 用途 |
|---|---|
| `sync.WaitGroup` | 等待一组任务 |
| `sync.Mutex` | 一次一个写者 |
| `sync.RwMutex` | 多个读者或一个写者 |
| `sync.Once` | 精确运行一个函数一次 |
| `sync.stdatomic` | 无锁的整数和指针操作 |

## 练习

1. 启动三个各自打印 id 的 goroutine，用 `WaitGroup` 汇合它们，
   然后打印 `done`。
2. 构建一个 channel 流水线：一个 goroutine 发送数字 1 到 10，第二个
   对它们求平方，主 goroutine 对结果求和。
3. 写一个带 `sync.Mutex` 的 `Counter`，运行 10 个各加 1 一千次的
   goroutine，并检查最终值是 10000。然后去掉锁，
   看看结果是否仍是 10000。

## 下一步

[第 15 章：Veb Web 框架](ch15-veb-web-framework.md)
