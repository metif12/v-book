# 并发

goroutine、channel 和共享状态。[并发](ch14-concurrency.md)有完整解释和其中的陷阱。

## 一个 goroutine 和一个 channel

channel 同步了两者，所以输出是确定性的：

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

## spawn 与 wait

`spawn` 保留返回值；`wait()` 收取它：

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

## 带缓冲的 channel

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

## 共享状态与 lock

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

`lock` 获取写锁，`rlock` 获取读锁；编译器会拒绝在锁之外访问 `shared` 值。

## 下一步

返回 [以示例学 V](by-example-01-hello-world.md)，或者深入[第 14 章：并发](ch14-concurrency.md)。
