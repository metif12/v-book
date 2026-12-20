# Bölüm 14: Eşzamanlılık

Çoğu program zamanını bekleyerek geçirir: bir disk, bir ağ yanıtı ya da uzun bir hesaplama için. Eşzamanlılık, programın bu bekleme sırasında başka bir şey yapmasını sağlar. V bunun için size üç araç verir:

- `go` bir fonksiyonu arka planda başlatır ve unutur.
- `spawn` bir fonksiyonu arka planda başlatır ve bekleyebileceğiniz bir tutamaç geri verir.
- Kanallar ve `sync` modülü çalışan parçalar arasında değer taşır ve
  paylaştıkları belleği korur.

Bu bölüm basit biçimlerle başlar ve bir eşzamanlı programın doğru mu yoksa sadece şanslı mı olduğuna karar veren ayrıntılarla biter.


## Bu bölümde

- [Görevleri başlatmak](ch14-01-starting-tasks.md)
- [Kanallar](ch14-02-channels.md)
- [Paylaşılan durum ve kilitler](ch14-03-shared-state-and-locks.md)
- [Atomikler ve select](ch14-04-atomics-and-select.md)
- [Yapılandırılmış eşzamanlılık](ch14-05-structured-concurrency.md)
- [Eşzamanlılık](ch14-06-by-example-concurrency.md)

## Derinlemesine

### Bir kanalı kapatmak gerçekte ne yapar

`close()`'tan sonra almalar tampon boşalana kadar sıfır değeriyle başarılı olmaya devam eder, sonra hemen sıfır değerini döndürür. Bunu tespit etmenin yolu `or` dalıdır:

```v
fn main() {
	ch := chan int{cap: 1}
	ch.close()
	x := <-ch
	println('received ${x}')
	println('closed: ${ch.closed}')
}
```
```output
received 0
closed: true
```

Kapalı bir kanala gönderme çalışma zamanı paniğidir (`V panic: push on closed
channel`). Bir gönderen bir kapatıcıyla yarışabiliyorsa göndermenin `or` biçimini kullanın:

```v
fn main() {
	ch := chan int{cap: 1}
	ch.close()
	ch <- 1 or { println('send failed: ${err}') }
	println('still running')
}
```
```output
send failed: channel closed
still running
```

`ch.closed` okunabilir bir özelliktir ve `ch.len` kaç değerin tamponlandığını bildirir.

`close()` ayrıca bir hata alabilir. Alıcılar onu `or` dalında görür, bu da bir kanalı bir üreticinin neden durduğunu bildirme yoluna çevirir:

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch.close(error('producer finished'))
	for {
		x := <-ch or {
			println('stopped: ${err}')
			break
		}
		println(x)
	}
}
```
```output
1
stopped: producer finished
```

### Bilinmeye değer kanal kuralları

V kanalları çift yönlüdür. Yalnızca gönderen ya da yalnızca alan kanal tipleri yoktur, bu yüzden şu derlenmez:

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

Bir kanal ayrıca yinelenebilir değildir. Bu bir derleme hatasıdır:

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

Bunun yerine `for { x := <-ch or { break } }` kullanın. Kanallar struct'lar ve hatta fonksiyon değerleri taşıyabilir:

```v
fn main() {
	ch := chan fn (){cap: 1}
	ch <- fn () {
		println('called from a channel')
	}
	f := <-ch
	f()
}
```
```output
called from a channel
```

### Closure'lar açıkça yakalar

Bir closure kullandığı her dış değişkeni köşeli parantez içinde listelemelidir. Derleyici örtük bir yakalamayı reddeder:

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

Düzeltme `fn [msg] () {`'dir. Bir döngünün içinde, yineleme başına bir kopya almak için döngü değişkenini yakalayın:

```v
fn main() {
	mut fns := []fn ()
	for i in 0 .. 3 {
		fns << fn [i] () {
			println(i)
		}
	}
	for f in fns {
		f()
	}
}
```
```output
0
1
2
```

`i`'yi listede yakalamak her closure'a kendi kopyasını verir, böylece üç fonksiyon `0 1 2` yazdırır.

### `go`, `spawn` ve metot alıcıları

`go` ve `spawn` fonksiyonlar ve metotlar üzerinde çalışır, ama `mut` değer alıcılı bir metot bu şekilde başlatılamaz:

```v ignore
struct Counter {
mut:
	n int
}

fn (mut c Counter) inc() {
	c.n++
}

fn main() {
	mut c := Counter{}
	go c.inc() // error: method in `spawn` statement cannot have non-reference mutable receiver
}
```

Bir referans alıcısı (`fn (c &Counter) read()`) kullanın ya da veriyi açıkça geçirin. Bir `go` çağrısı ayrıca dönüş değerini sessizce atar; onu koruyan biçim `spawn`'dır:

```v
fn work() int {
	return 1
}

fn main() {
	go work() // the 1 is thrown away
	t := spawn work()
	println(t.wait())
}
```

### Süreç `main` ile biter

`main` döndüğünde, goroutine'ler hâlâ çalışıyor olsa bile süreç çıkar:

```v
import time

fn main() {
	go fn () {
		time.sleep(5 * time.second)
		println('never printed')
	}()
	println('main returns now')
}
```

`WaitGroup.wait()` ya da `handle.wait()`'in önemli olmasının nedeni budur: birleştirme olmadan bir arka plan görevi işinin ortasında öldürülebilir.

### Worker havuzu

Kanallar ve bir WaitGroup standart worker havuzunda birleşir: üreticiler işleri gönderir, worker'lar onları tüketir ve iş kanalı kapatılınca worker'lar sona erer.

```v
import sync

fn worker(jobs chan int, results chan int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	for {
		job := <-jobs or { break }
		results <- job * job
	}
}

fn main() {
	jobs := chan int{cap: 10}
	results := chan int{cap: 10}
	mut wg := sync.new_waitgroup()
	for _ in 0 .. 3 {
		wg.add(1)
		go worker(jobs, results, mut wg)
	}
	for i in 1 .. 6 {
		jobs <- i
	}
	jobs.close()
	wg.wait()
	results.close()
	mut sum := 0
	for {
		r := <-results or { break }
		sum += r
	}
	println(sum)
}
```

Toplam her zaman 55'tir (`1 + 4 + 9 + 16 + 25`), ama hangi worker'ın hangi kareyi hesapladığı sabit değildir.

### Paylaşılan değişkenler ve closure'lar

Bir `shared` değişken bir closure'a yakalanıp orada kilitlenemez: yakalama onu kopyalar ve kopya artık paylaşılan değildir. Derleyici şöyle der:
`` `counter` must be declared as `shared` variable to be locked ``. Paylaşılan veriyi `shared` parametreli bir fonksiyona geçirin ya da goroutine'ler arası iş için mutex korumalı bir struct kullanın.

### `goroutines` modülü

Standart kütüphane ayrıca README'sinde deneysel olarak işaretlenmiş bir `goroutines` modülü sunar. Go tarzı bir GMP zamanlayıcısını (OS thread'leri üzerinde çoklanan goroutine'ler) tanımlar ve `import goroutines` sıradan `go` sözdizimiyle birlikte derlenir. Deneysel olduğu için bu bölümde gösterilen `go` ve `spawn` biçimleri güvenebileceğiniz şeylerdir.

### Yarışları bulma

Desteklenen platformlarda ThreadSanitizer altında çalışmak için `-race` ile derleyin:

```bash
v -race run main.v
```

Yarış derlemeleri çakışan erişimleri yığın izleriyle bildirir. Daha yavaştırlar ve daha çok bellek kullanırlar ve her hedefte bulunmazlar - Windows'ta `v -race` desteklenen platformların listesini bildirir. Onları CI'da kullanın, varsayılan derlemeniz olarak değil.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `main`'in `go`'yu beklemesini beklemek | Süreç goroutine çalışmadan çıkabilir | `sync.WaitGroup` ya da `spawn(...).wait()` kullanın |
| Paylaşılan veriye kilitsiz dokunmak | Veri yarışı: sonuçlar zamanlamaya bağlıdır | `sync.Mutex` ya da `shared` + `lock`/`rlock` |
| Bir değişkeni closure'da örtük yakalamak | Derleme hatası: must be explicitly listed as inherited variable | `fn [x] () {` yazın |
| `mut` değer alıcısında `go c.inc()` | Derleme hatası: non-reference mutable receiver | Bir `&T` alıcısı kullanın ya da değerleri geçirin |
| `for x in ch` | Derleme hatası: cannot index `chan T` | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | Derleme hatası: kanallar çift yönlüdür | Düz `chan T` kullanın |
| `or` olmadan kapalı kanala göndermek | Çalışma zamanı paniği: push on closed channel | `ch <- v or { ... }` |
| Kopyalanmış bir `shared` değişkeni kilitlemek | Derleme hatası: closure kopyası shared değildir | `shared` parametre olarak geçirin ya da bir mutex kullanın |

## Başvuru

| İşlem | Anlamı |
|---|---|
| `go f()` | `f`'yi eşzamanlı başlat, sonucunu at |
| `t := spawn f()` | `f`'yi başlat, bir tutamaç tut |
| `t.wait()` | Bitene kadar blokla, sonucu döndür |
| `ch := chan T{}` | Tamponsuz kanal |
| `ch := chan T{cap: n}` | `n` değere yer olan tamponlu kanal |
| `ch <- v` | Gönder (dolduğunda ya da tamponsuzken bloklar) |
| `x := <-ch` | Al (boşken bloklar) |
| `x := <-ch or { ... }` | Al, kapalı kanal için bir dalla |
| `ch <- v or { ... }` | Gönder, kapalı kanal için bir dalla |
| `ch.close()` | Artık gönderme yok |
| `ch.closed` / `ch.len` | Kapalı bayrağı / tamponlanmış değerler |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | Bloklamaz, `.success` ya da `.not_ready` döndürür |
| `select { ... }` | İlk hazır kanal işlemi kazanır |
| `lock x { ... }` / `rlock x { ... }` | Bir `shared` değişkene özel / paylaşımlı erişim |

| `sync` öğesi | Kullanımı |
|---|---|
| `sync.WaitGroup` | Bir görev grubunu bekle |
| `sync.Mutex` | Aynı anda tek yazar |
| `sync.RwMutex` | Çok okuyucu ya da tek yazar |
| `sync.Once` | Bir fonksiyonu tam olarak bir kez çalıştır |
| `sync.stdatomic` | Kilitsiz tamsayı ve pointer işlemleri |

## Alıştırmalar

1. Her biri kendi id'sini yazdıran üç goroutine başlatın, onları bir
   `WaitGroup` ile birleştirin ve ardından `done` yazdırın.
2. Bir kanal boru hattı kurun: bir goroutine 1'den 10'a sayıları gönderir, ikincisi
   onların karesini alır ve ana goroutine sonuçları toplar.
3. `sync.Mutex` ile bir `Counter` yazın, her biri bin kez 1 ekleyen 10 goroutine
   çalıştırın ve son değerin 10000 olduğunu kontrol edin. Sonra kilidi kaldırın ve
   sonucun hâlâ 10000 olup olmadığına bakın.

## Sonraki

[Bölüm 15: C Birlikte Çalışma](ch15-c-interop.md)
