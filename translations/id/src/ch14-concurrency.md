# Bab 14: Konkurensi

Sebagian besar program menghabiskan waktunya menunggu: disk, jawaban jaringan, atau perhitungan panjang. Konkurensi memungkinkan program melakukan hal lain selama penantian itu. V memberi Anda tiga alat untuknya:

- `go` memulai fungsi di latar belakang dan melupakannya.
- `spawn` memulai fungsi di latar belakang dan mengembalikan handle yang bisa Anda tunggu.
- Channel dan modul `sync` memindahkan nilai antar bagian yang berjalan dan melindungi memori yang mereka bagi.

Bab ini dimulai dengan bentuk-bentuk sederhana dan berakhir dengan detail yang menentukan apakah program konkuren itu benar atau hanya beruntung.


## Di bab ini

- [Memulai tugas](ch14-01-starting-tasks.md)
- [Channel](ch14-02-channels.md)
- [State bersama dan lock](ch14-03-shared-state-and-locks.md)
- [Atomik dan select](ch14-04-atomics-and-select.md)
- [Konkurensi terstruktur](ch14-05-structured-concurrency.md)
- [Konkurensi](ch14-06-by-example-concurrency.md)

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

[Bab 15: C Interop](ch15-c-interop.md)
