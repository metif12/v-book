# Конкурентность

Горутины, каналы и разделяемое состояние. [Конкурентность](ch14-concurrency.md)
содержит полное объяснение и подводные камни.

## Горутина и канал

Канал синхронизирует их, поэтому вывод детерминирован:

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

## spawn и wait

`spawn` сохраняет возвращаемое значение; `wait()` его забирает:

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

## Буферизованный канал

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

## Разделяемое состояние и lock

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

`lock` берёт блокировку на запись, а `rlock` - на чтение; компилятор запрещает
обращаться к значению `shared` вне блокировки.

## Далее

Вернитесь к [Глава 15: Интероперабельность с C](ch15-c-interop.md) или углубитесь в
[Главу 14: Конкурентность](ch14-concurrency.md).
