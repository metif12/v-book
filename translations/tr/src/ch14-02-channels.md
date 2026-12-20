# Kanallar

Bir kanal goroutine'ler arasında tipli bir borudur. Gönderme solda `<-` kullanır, alma sağda:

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

`chan int{}` tamponsuzdur: bir gönderme, biri alana kadar bloklar. `chan int{cap: 2}` iki değere yer vardır, yani yukarıdaki göndermeler bloklamaz. İşi başka bir goroutine'e devretmenin klasik yolu budur:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

Ana goroutine, gönderen 42'yi koyana kadar `<-ch`'de bloklar.

## Bir kanalı kapatma

`close()` artık değer gönderilmeyeceğini söyler. Kapalı bir kanaldan alma, öğenin sıfır değerini döndürür ve `or` dalı size gerçek bir değer gelmek yerine kanalın kapandığını söyler:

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

Bu `for` + `or { break }` deseni V'de bir kanalı boşaltmanın yoludur: `for x in ch` biçimi yoktur.

## Bloklamayan gönderme ve alma

`try_push` ve `try_pop` asla bloklamaz. Bir enum döndürürler: işlem gerçekleştiğinde `.success`, kanal şu anda bir değeri kabul edemiyor ya da veremiyorsa `.not_ready`:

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
