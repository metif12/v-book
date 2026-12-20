# State bersama dan lock

Dua goroutine yang menulis variabel yang sama tanpa koordinasi menghasilkan data race: hasilnya bergantung pada waktu. `sync.Mutex` membuat bagian kode yang menyentuh nilai itu berjalan untuk satu goroutine dalam satu waktu:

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

Jaga bagian yang terkunci tetap pendek: semua yang ada di dalamnya, termasuk `println` yang lambat, membuat goroutine lain menunggu.

Ketika banyak goroutine membaca dan sedikit menulis, `sync.RwMutex` membiarkan pembaca berjalan bersamaan sementara penulis mendapat akses eksklusif:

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

`sync.Once` adalah primitif sehari-hari ketiga: ia menjalankan fungsi tepat sekali, bahkan ketika beberapa goroutine memanggilnya:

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

`sync.arc` adalah primitif kepemilikan bersama: sebuah `Arc[T]` menjaga satu nilai heap tetap hidup selama beberapa pemilik memegang klonnya, dan membebaskannya ketika pemilik terakhir di-drop. Penghitungnya diperbarui secara atomik, jadi klon bisa melintasi batas goroutine:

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

Ia memerlukan ownership mode (`v -ownership run main.v`): dengan ownership dilacak, kompiler tahu kapan setiap handle keluar dari scope dan di-drop. Sebuah `Weak[T]` (`shared.downgrade()`, lalu `weak.upgrade()`) bisa mengamati alokasi tanpa menjaganya tetap hidup. Bab 18 membahas ownership mode itu sendiri.

## Variabel shared

V juga punya penanda `shared` di level bahasa. Variabel shared hanya bisa disentuh di dalam blok `lock` (tulis) atau `rlock` (baca), dan kompiler menegakkannya:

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

Mengakses `total` di luar blok lock adalah compile error, bukan kejutan runtime. Penanda yang sama bekerja pada field struct:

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
