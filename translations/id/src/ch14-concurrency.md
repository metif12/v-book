# Bab 14: Konkurensi

Sebagian besar program menghabiskan waktunya menunggu: disk, jawaban jaringan, atau perhitungan panjang. Konkurensi memungkinkan program melakukan hal lain selama penantian itu. V memberi Anda tiga alat untuknya:

- `go` memulai fungsi di latar belakang dan melupakannya.
- `spawn` memulai fungsi di latar belakang dan mengembalikan handle yang bisa Anda tunggu.
- Channel dan modul `sync` memindahkan nilai antar bagian yang berjalan dan melindungi memori yang mereka bagi.

Bab ini dimulai dengan bentuk-bentuk sederhana dan berakhir dengan detail yang menentukan apakah program konkuren itu benar atau hanya beruntung.

## Dasarnya

### Memulai pekerjaan dengan `go`

Letakkan `go` di depan pemanggilan fungsi dan pemanggilan itu berjalan bersamaan dengan sisa program:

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

`go` langsung kembali. Urutan baris di atas tidak tetap, dan program bahkan bisa selesai sebelum worker mencetak apa pun. Itulah inti goroutine: ia pekerjaan independen, bukan pemanggilan fungsi yang bisa Anda andalkan.

Pemanggilan `go` membuang nilai kembalian apa pun. Jika Anda butuh hasilnya, pakai `spawn`.

### Menggabungkan satu tugas dengan `spawn`

`spawn` juga memulai fungsinya, tetapi mengembalikan handle thread. Memanggil `wait()` pada handle memblokir sampai fungsi selesai dan memberi Anda nilai kembaliannya:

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

`wait()` hanya bisa dipanggil sekali per handle (panggilan kedua gagal saat runtime), dan itulah yang mengubah tugas latar belakang menjadi tugas yang digabung. Closure juga bekerja:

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

### Menunggu sekelompok tugas dengan `sync.WaitGroup`

Ketika beberapa goroutine harus semuanya selesai sebelum program melanjutkan, pakai `sync.WaitGroup`. Tambahkan satu ke penghitung sebelum memulai setiap tugas, tandai selesai ketika tugas berakhir, dan tunggu penghitungnya mencapai nol:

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

`defer` menjamin `done()` bahkan jika worker return lebih awal lewat `return`. Memanggil `add` setelah `wait` dimulai adalah bug: wait bisa kembali saat tugas baru masih berjalan.

### Channel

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

### Menutup channel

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

### Pengiriman dan penerimaan non-blocking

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

### Melindungi state bersama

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

### Variabel shared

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

### Atomics

Untuk satu integer atau pointer, lock lebih berat dari yang diperlukan. `sync.stdatomic` menyediakan operasi atomik yang aman antar goroutine:

```v
import sync.stdatomic

fn main() {
	mut counter := stdatomic.new_atomic(u64(0))
	counter.add(1)
	counter.add(1)
	println(counter.load())
	println(counter.compare_and_swap(2, 10))
	println(counter.load())
}
```
```output
2
true
10
```

### `select`

`select` menunggu beberapa operasi channel sekaligus dan menjalankan cabang yang siap lebih dulu. Cabang timeout ditulis sebagai durasi:

```v
import time

fn main() {
	ch := chan int{}
	select {
		x := <-ch {
			println('got ${x}')
		}
		50 * time.millisecond {
			println('timeout')
		}
	}
}
```
```output
timeout
```

`select` juga bisa mengirim, dan cabang `else` berjalan ketika tidak ada yang siap:

```v
fn main() {
	a := chan int{cap: 1}
	b := chan string{}
	select {
		a <- 42 {
			println('sent ${<-a}')
		}
		x := <-b {
			println('got ${x}')
		}
		else {
			println('nothing ready')
		}
	}
}
```
```output
sent 42
```

## Menyelam lebih dalam

### Apa arti menutup channel sebenarnya

Setelah `close()`, receive terus berhasil dengan nilai nol sampai buffer kosong, lalu segera mengembalikan nilai nol. Cabang `or` adalah cara mendeteksinya:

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

Mengirim ke channel yang tertutup adalah panic runtime (`V panic: push on closed channel`). Ketika pengirim mungkin berlomba dengan penutup, pakai bentuk `or` dari pengiriman:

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

`ch.closed` adalah properti yang bisa dibaca, dan `ch.len` melaporkan berapa nilai yang dibuffer.

`close()` juga bisa menerima error. Penerima melihatnya di cabang `or`, yang mengubah channel menjadi cara melaporkan mengapa produsen berhenti:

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

### Aturan channel yang layak diketahui

Channel V bersifat dua arah. Tidak ada tipe channel khusus kirim atau khusus terima, jadi ini tidak bisa dikompilasi:

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

Channel juga tidak iterable. Ini compile error:

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

Pakai `for { x := <-ch or { break } }` sebagai gantinya. Channel bisa membawa struct dan bahkan nilai fungsi:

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

### Closure menangkap secara eksplisit

Closure harus mendaftar setiap variabel luar yang dipakainya di kurung siku. Kompiler menolak tangkapan implisit:

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

Perbaikannya `fn [msg] () {`. Di dalam loop, tangkap variabel loop untuk mendapat satu salinan per iterasi:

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

Menangkap `i` ke dalam daftar memberi setiap closure salinannya sendiri, jadi ketiga fungsi mencetak `0 1 2`.

### `go`, `spawn`, dan receiver metode

`go` dan `spawn` bekerja pada fungsi dan metode, tetapi metode dengan receiver nilai `mut` tidak bisa dimulai dengan cara ini:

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

Pakai receiver referensi (`fn (c &Counter) read()`) atau teruskan datanya secara eksplisit. Pemanggilan `go` juga membuang nilai kembalian secara diam-diam; `spawn` adalah bentuk yang menyimpannya:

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

### Proses berakhir bersama `main`

Ketika `main` return, proses keluar, bahkan jika goroutine masih berjalan:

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

Itulah sebabnya `WaitGroup.wait()` atau `handle.wait()` penting: tanpa penggabungan, tugas latar belakang bisa dibunuh di tengah pekerjaannya.

### Worker pool

Channel dan WaitGroup bergabung menjadi worker pool standar: produsen mengirim job, worker mengonsumsinya, dan menutup channel job mengakhiri para worker.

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

Jumlahnya selalu 55 (`1 + 4 + 9 + 16 + 25`), tetapi worker mana yang menghitung kuadrat mana tidak tetap.

### Variabel shared dan closure

Variabel `shared` tidak bisa ditangkap ke dalam closure lalu dikunci di sana: tangkapannya menyalinnya, dan salinannya tidak lagi shared. Kompiler berkata `` `counter` must be declared as `shared` variable to be locked ``. Teruskan data shared ke fungsi yang dideklarasikan dengan parameter `shared`, atau pakai struct yang dilindungi mutex untuk pekerjaan antar goroutine.

### Modul `goroutines`

Standard library juga menyertakan modul `goroutines`, ditandai eksperimental di README-nya. Ia mendeskripsikan scheduler GMP bergaya Go (goroutine dimultipleks di atas thread OS), dan `import goroutines` dikompilasi berdampingan dengan sintaks `go` biasa. Karena eksperimental, bentuk `go` dan `spawn` yang ditunjukkan bab ini adalah yang bisa diandalkan.

### Menemukan race

Di platform yang didukung, kompilasi dengan `-race` untuk berjalan di bawah ThreadSanitizer:

```bash
v -race run main.v
```

Build race melaporkan akses yang bertentangan beserta stack trace-nya. Mereka lebih lambat dan memakai lebih banyak memori, dan tidak tersedia di setiap target - `v -race` di Windows melaporkan daftar platform yang didukung. Pakai di CI, bukan sebagai build default Anda.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Mengira `main` menunggu `go` | Proses bisa keluar sebelum goroutine berjalan | Pakai `sync.WaitGroup` atau `spawn(...).wait()` |
| Menyentuh data bersama tanpa lock | Data race: hasilnya bergantung waktu | `sync.Mutex`, atau `shared` + `lock`/`rlock` |
| Menangkap variabel di closure secara implisit | Compile error: must be explicitly listed as inherited variable | Tulis `fn [x] () {` |
| `go c.inc()` pada receiver nilai `mut` | Compile error: non-reference mutable receiver | Pakai receiver `&T` atau teruskan nilainya |
| `for x in ch` | Compile error: cannot index `chan T` | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | Compile error: channels are bidirectional | Pakai `chan T` biasa |
| Mengirim ke channel tertutup tanpa `or` | Panic runtime: push on closed channel | `ch <- v or { ... }` |
| Mengunci variabel `shared` yang tersalin | Compile error: the closure copy is not shared | Teruskan sebagai parameter `shared` atau pakai mutex |

## Referensi

| Operasi | Arti |
|---|---|
| `go f()` | Mulai `f` bersamaan, buang hasilnya |
| `t := spawn f()` | Mulai `f`, simpan handle |
| `t.wait()` | Blokir sampai selesai, kembalikan hasilnya |
| `ch := chan T{}` | Channel tanpa buffer |
| `ch := chan T{cap: n}` | Channel berbuffer dengan ruang `n` nilai |
| `ch <- v` | Kirim (memblokir saat penuh atau tanpa buffer) |
| `x := <-ch` | Terima (memblokir saat kosong) |
| `x := <-ch or { ... }` | Terima, dengan cabang untuk channel tertutup |
| `ch <- v or { ... }` | Kirim, dengan cabang untuk channel tertutup |
| `ch.close()` | Tidak ada lagi pengiriman |
| `ch.closed` / `ch.len` | Flag tertutup / nilai yang dibuffer |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | Non-blocking, mengembalikan `.success` atau `.not_ready` |
| `select { ... }` | Operasi channel pertama yang siap menang |
| `lock x { ... }` / `rlock x { ... }` | Akses eksklusif / bersama ke variabel `shared` |

| Item `sync` | Kegunaan |
|---|---|
| `sync.WaitGroup` | Menunggu sekelompok tugas |
| `sync.Mutex` | Satu penulis dalam satu waktu |
| `sync.RwMutex` | Banyak pembaca atau satu penulis |
| `sync.Once` | Menjalankan fungsi tepat sekali |
| `sync.stdatomic` | Operasi integer dan pointer bebas lock |

## Latihan

1. Mulai tiga goroutine yang masing-masing mencetak id-nya, gabungkan dengan `WaitGroup`, dan cetak `done` setelahnya.
2. Bangun pipeline channel: satu goroutine mengirim angka 1 sampai 10, yang kedua mengkuadratkannya, dan goroutine utama menjumlahkan hasilnya.
3. Tulis `Counter` dengan `sync.Mutex`, jalankan 10 goroutine yang masing-masing menambah 1 seribu kali, dan periksa nilai akhirnya 10000. Lalu hapus lock-nya dan lihat apakah hasilnya tetap 10000.

## Berikutnya

[Bab 15: Web Framework Veb](ch15-veb-web-framework.md)
