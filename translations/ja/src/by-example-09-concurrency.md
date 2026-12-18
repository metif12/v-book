# 並行性

ゴルーチン、チャネル、共有状態。[並行性](ch14-concurrency.md)に完全な説明と罠があります。

## ゴルーチンとチャネル

チャネルが2つを同期させるので、出力は決定的です：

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

## spawnとwait

`spawn`は戻り値を保持し、`wait()`がそれを回収します：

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

## バッファ付きチャネル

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

## 共有状態とlock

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

`lock`は書き込みロックを、`rlock`は読み取りロックを取ります。コンパイラは`shared`の値にロックの外から触れることを拒否します。

## 次へ

[例で学ぶV](by-example-01-hello-world.md)へ戻るか、[第14章：並行性](ch14-concurrency.md)へ深く進んでください。
