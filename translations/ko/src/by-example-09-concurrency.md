# 동시성

고루틴, 채널, 공유 상태. [동시성](ch14-concurrency.md)에 전체 설명과 함정이 있습니다.

## 고루틴과 채널

채널이 둘을 동기화하므로 출력은 결정적입니다:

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

## spawn과 wait

`spawn`은 반환값을 보관하고, `wait()`가 그것을 받아 옵니다:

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

## 버퍼가 있는 채널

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

## 공유 상태와 lock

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

`lock`은 쓰기 잠금을, `rlock`은 읽기 잠금을 잡습니다; 컴파일러는 그중 하나 밖에서 `shared` 값을 건드리는 것을 거부합니다.

## 다음

[예제로 배우는 V](by-example-01-hello-world.md)로 돌아가거나, [Chapter 14: 동시성](ch14-concurrency.md)으로 더 깊이 들어가세요.
