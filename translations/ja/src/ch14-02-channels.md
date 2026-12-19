# Channels

チャネルはgoroutine間の型付きのパイプです。送信は`<-`を左に、受信は右に置きます：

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

`chan int{}`はバッファなしです：送信は誰かが受信するまでブロックします。`chan int{cap: 2}`は2つの値の余地があるので、上の送信はブロックしません。これは別のgoroutineに仕事を渡す古典的な方法です：

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

mainのgoroutineは送信側が42を入れるまで`<-ch`でブロックします。

## チャネルを閉じる

`close()`はもう値が送られないことを伝えます。閉じたチャネルからの受信は要素のゼロ値を返し、`or`の分岐が、本物の値が届いたのではなくチャネルが閉じたことを教えてくれます：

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

この`for` + `or { break }`の形がVでチャネルを空にする方法です：`for x in ch`の形はありません。

## ブロックしない送受信

`try_push`と`try_pop`は決してブロックしません。enumを返します：操作が起きたら`.success`、今はチャネルが値を受け取れないか供給できないなら`.not_ready`：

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
