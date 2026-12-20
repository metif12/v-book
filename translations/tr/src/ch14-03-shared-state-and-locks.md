# Paylaşılan durum ve kilitler

Aynı değişkene koordinasyonsuz yazan iki goroutine bir veri yarışı üretir: sonuç zamanlamaya bağlıdır. Bir `sync.Mutex`, değere dokunan kod kesitinin aynı anda tek bir goroutine için çalışmasını sağlar:

```v
import sync

struct Counter {
mut:
	mu    &sync.Mutex
	count int
}

fn (mut c Counter) add(n int) {
	c.mu.lock()
	c.count += n
	c.mu.unlock()
}

fn (c Counter) get() int {
	c.mu.lock()
	defer {
		c.mu.unlock()
	}
	return c.count
}

fn main() {
	mut c := &Counter{
		mu:    sync.new_mutex()
		count: 0
	}
	c.add(5)
	c.add(3)
	println(c.get())
}
```
```output
8
```

Kilitli kesiti kısa tutun: içindeki her şey, yavaş bir `println` dahil, diğer goroutine'leri bekletir.

Çok sayıda goroutine okur ve az yazarsa `sync.RwMutex`, okuyucuların aynı anda çalışmasına izin verirken bir yazara özel erişim verir:

```v
import sync

struct Cache {
mut:
	mu   &sync.RwMutex
	data map[string]int
}

fn (mut c Cache) set(key string, value int) {
	c.mu.lock()
	c.data[key] = value
	c.mu.unlock()
}

fn (c Cache) get(key string) int {
	c.mu.rlock()
	defer {
		c.mu.runlock()
	}
	return c.data[key]
}

fn main() {
	mut c := &Cache{
		mu:   sync.new_rwmutex()
		data: map[string]int{}
	}
	c.set('a', 1)
	c.set('b', 2)
	println(c.get('a'))
	println(c.get('b'))
}
```
```output
1
2
```

`sync.Once` üçüncü günlük ilkeldir: birkaç goroutine çağırsa bile bir fonksiyonu tam olarak bir kez çalıştırır:

```v
import sync

fn main() {
	mut once := sync.new_once()
	once.do(fn () {
		println('runs once')
	})
	once.do(fn () {
		println('never printed')
	})
}
```
```output
runs once
```

`sync.arc` paylaşımlı sahiplik ilkelidir: bir `Arc[T]`, birkaç sahip onun klonlarını tutarken tek bir heap değerini canlı tutar ve son sahip düştüğünde onu serbest bırakır. Sayaç atomik olarak güncellenir, yani klonlar goroutine sınırlarını aşabilir:

```v ignore
import sync.arc

struct Config {
	name string
}

fn main() {
	shared := arc.new(Config{ name: 'server' })
	copy := shared.clone()
	println(copy.get().name)       // both handles see the same value
	println(shared.strong_count()) // 2
}
```

Sahiplik modunu (`v -ownership run main.v`) gerektirir: sahiplik izlendiğinde derleyici her tutamacın kapsamdan ne zaman çıkıp düşeceğini bilir. Bir `Weak[T]` (`shared.downgrade()`, ardından `weak.upgrade()`) ayırmayı canlı tutmadan gözlemleyebilir. Bölüm 18 sahiplik modunun kendisini kapsar.

## Paylaşılan değişkenler

V'de ayrıca dil düzeyinde bir `shared` işaretçisi vardır. Paylaşılan bir değişkene yalnızca `lock` (yazma) ya da `rlock` (okuma) bloklarının içinde dokunulabilir ve derleyici bunu zorunlu kılar:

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

`total`'a bir kilit bloğunun dışında erişmek çalışma zamanı sürprizi değil, bir derleme hatasıdır. Aynı işaretçi struct alanlarında da çalışır:

```v
struct Account {
mut:
	balance shared i64
}

fn (mut a Account) deposit(n i64) {
	lock a.balance {
		a.balance += n
	}
}

fn (a Account) total() i64 {
	rlock a.balance {
		return a.balance
	}
}

fn main() {
	mut a := Account{}
	a.deposit(10)
	a.deposit(5)
	println(a.total())
}
```
```output
15
```
