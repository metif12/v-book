# Görevleri başlatmak

Bir fonksiyon çağrısının önüne `go` koyun ve çağrı programın geri kalanıyla eşzamanlı çalışır:

```v
fn worker(id int) {
	println('worker ${id}')
}

fn main() {
	for i in 0 .. 3 {
		go worker(i)
	}
	println('main done')
}
```

`go` hemen döner. Yukarıdaki satırların sırası sabit değildir ve program bir worker hiçbir şey yazdırmadan bile bitebilir. Bir goroutine'in amacı budur: bağımsız bir iştir, güvenebileceğiniz bir fonksiyon çağrısı değil.

Bir `go` çağrısı dönüş değerini ne olursa olsun atar. Sonuca ihtiyacınız varsa `spawn` kullanın.

## `spawn` ile tek bir görevi birleştirme

`spawn` fonksiyonu da başlatır, ama bir thread tutamacı döndürür. Tutamaç üzerinde `wait()` çağırmak, fonksiyon bitene kadar bekler ve dönüş değerini verir:

```v
fn square(n int) int {
	return n * n
}

fn main() {
	t := spawn square(6)
	println(t.wait())
}
```
```output
36
```

`wait()` tutamaç başına yalnızca bir kez çağrılabilir (ikinci çağrı çalışma zamanında başarısız olur) ve bir arka plan görevini birleştirilmiş bir göreve çeviren şey odur. Bir closure da çalışır:

```v
fn main() {
	t := spawn fn () int {
		return 6 * 7
	}()
	println(t.wait())
}
```
```output
42
```

## `sync.WaitGroup` ile bir grubu bekleme

Birkaç goroutine'in hepsi program devam etmeden önce bitmeliyse bir `sync.WaitGroup` kullanın. Her görevi başlatmadan önce sayaca bir ekleyin, görev bitince tamamlandı olarak işaretleyin ve sayacın sıfıra inmesini bekleyin:

```v
import sync

fn worker(id int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	println('worker ${id} done')
}

fn main() {
	mut wg := sync.new_waitgroup()
	for i in 0 .. 3 {
		wg.add(1)
		go worker(i, mut wg)
	}
	wg.wait()
	println('all workers finished')
}
```

`defer`, worker bir `return` ile erken dönse bile `done()` garantiler. `wait` başladıktan sonra `add` çağırmak bir hatadır: yeni görev hâlâ çalışırken bekleme dönebilir.
