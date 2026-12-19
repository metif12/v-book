# Channels

channel 是 goroutine 之间的带类型管道。发送把 `<-` 放在左边，
接收把它放在右边：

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

`chan int{}` 是无缓冲的：发送会阻塞，直到有人接收。`chan int{cap: 2}`
有两个值的空间，所以上面的发送不会阻塞。这是把工作交给另一个
goroutine 的经典方式：

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

主 goroutine 在 `<-ch` 上阻塞，直到发送者放入 42。

## 关闭 channel

`close()` 表示不会再有值被发送。从已关闭的 channel 接收
会返回元素的零值，而 `or` 分支告诉你 channel
已关闭，而不是真的有值到达：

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

这个 `for` + `or { break }` 模式就是在 V 中排空 channel 的方式：没有
`for x in ch` 这种形式。

## 非阻塞发送与接收

`try_push` 和 `try_pop` 从不阻塞。它们返回一个枚举：操作发生时是
`.success`，channel 此刻无法接受或提供值
时是 `.not_ready`：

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
