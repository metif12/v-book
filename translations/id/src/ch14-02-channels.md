# Channels

Channel adalah pipa bertipe antar goroutine. Mengirim memakai `<-` di kiri, menerima memakainya di kanan:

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

`chan int{}` tanpa buffer: pengiriman memblokir sampai ada yang menerima. `chan int{cap: 2}` punya ruang untuk dua nilai, jadi pengiriman di atas tidak memblokir. Ini cara klasik menyerahkan pekerjaan ke goroutine lain:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

Goroutine utama memblokir pada `<-ch` sampai pengirim memasukkan 42.

## Menutup channel

`close()` menyatakan bahwa tidak ada lagi nilai yang akan dikirim. Receive dari channel yang tertutup mengembalikan nilai nol elemennya, dan cabang `or` memberi tahu Anda bahwa channel tertutup alih-alih ada nilai sungguhan yang datang:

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

Pola `for` + `or { break }` ini adalah cara menguras channel di V: tidak ada bentuk `for x in ch`.

## Pengiriman dan penerimaan non-blocking

`try_push` dan `try_pop` tidak pernah memblokir. Keduanya mengembalikan enum: `.success` ketika operasinya terjadi, `.not_ready` ketika channel tidak bisa menerima atau menyediakan nilai saat itu:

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
