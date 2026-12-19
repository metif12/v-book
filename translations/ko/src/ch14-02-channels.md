# Channels

채널은 고루틴 사이의 타입 있는 파이프입니다. 보낼 때는 왼쪽에, 받을 때는 오른쪽에 `<-`를 씁니다:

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

`chan int{}`는 버퍼가 없습니다: 누군가 받을 때까지 보내기가 블록합니다. `chan int{cap: 2}`는 값 두 개를 담을 공간이 있어서 위의 보내기가 블록하지 않습니다. 다음은 다른 고루틴에 일을 넘기는 고전적인 방법입니다:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

main 고루틴은 보내는 쪽이 42를 넣을 때까지 `<-ch`에서 블록합니다.

## 채널 닫기

`close()`는 더 이상 값이 보내지지 않을 것이라고 말합니다. 닫힌 채널에서 받으면 원소의 영값이 반환되고, `or` 분기가 실제 값이 도착한 것이 아니라 채널이 닫혔음을 알려 줍니다:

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

이 `for` + `or { break }` 패턴이 V에서 채널을 비우는 방법입니다: `for x in ch` 형태는 없습니다.

## 블록하지 않는 보내기와 받기

`try_push`와 `try_pop`은 절대 블록하지 않습니다. enum을 반환합니다: 연산이 일어났으면 `.success`, 채널이 지금 값을 받아들이거나 공급할 수 없으면 `.not_ready`:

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
