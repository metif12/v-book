# Eşzamanlılık

Goroutine'ler, kanallar ve paylaşılan durum. Tam açıklama ve tuzaklar [Eşzamanlılık](ch14-concurrency.md) içinde.

## Bir goroutine ve bir kanal

Bir kanal ikisini senkronize eder, bu yüzden çıktı belirlenimcidir:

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

## spawn ve wait

`spawn` dönüş değerini tutar; `wait()` onu toplar:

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

## Tamponlu bir kanal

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

## Paylaşılan durum ve lock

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

`lock` bir yazma kilidi, `rlock` ise bir okuma kilidi alır; derleyici bir `shared` değere kilit dışında dokunmayı reddeder.

## Sonraki

[Bölüm 15: C Birlikte Çalışma](ch15-c-interop.md)'ye geri dönün ya da [Bölüm 14: Eşzamanlılık](ch14-concurrency.md) içinde daha derine inin.
