# Konkurensi

Goroutine, channel dan state bersama. [Konkurensi](ch14-concurrency.md) berisi penjelasan lengkap dan jebakannya.

## Goroutine dan channel

Channel menyinkronkan keduanya, sehingga output-nya deterministik:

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

## spawn dan wait

`spawn` menyimpan nilai kembalian; `wait()` mengumpulkannya:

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

## Channel berbuffer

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

## State bersama dan lock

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

`lock` mengambil write lock dan `rlock` read lock; kompiler menolak menyentuh nilai `shared` di luar keduanya.

## Berikutnya

Kembali ke [V dengan Contoh](by-example-01-hello-world.md), atau lebih dalam ke [Bab 14: Konkurensi](ch14-concurrency.md).
