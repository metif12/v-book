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
