# Starting Tasks

在函数调用前面加上 `go`，该调用就会与程序其余部分
并发运行：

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

`go` 立即返回。上面各行的顺序并不固定，程序甚至可能在
某个 worker 打印任何东西之前就结束。这就是 goroutine 的意义：
它是独立的工作，而不是你可以依赖的函数调用。

`go` 调用会丢弃任何返回值。如果你需要结果，请使用 `spawn`。

## 用 `spawn` 汇合单个任务

`spawn` 也会启动函数，但返回一个线程句柄。在句柄上调用 `wait()`
会阻塞直到函数完成，并给你它的返回值：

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

每个句柄只能调用一次 `wait()`（第二次调用会在运行时失败），
它就是把后台任务变成汇合任务的东西。闭包也可以：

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

## 用 `sync.WaitGroup` 等待一组任务

当多个 goroutine 都必须在程序继续之前完成时，使用
`sync.WaitGroup`。在启动每个任务前把计数器加一，任务结束时标记完成，
然后等待计数器归零：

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

`defer` 保证即使 worker 通过 `return` 提前返回，`done()` 也会执行。
在 `wait` 开始之后再调用 `add` 是一个 bug：等待可能在
新任务仍在运行时返回。
