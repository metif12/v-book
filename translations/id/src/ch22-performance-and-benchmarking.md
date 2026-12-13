# Performa dan Benchmarking

Optimalkan yang sudah Anda ukur, dan berhenti ketika pengukuran mengatakan Anda boleh berhenti. Bab ini menunjukkan cara mengukur program V, apa yang biasanya ditunjuk angka-angkanya, dan perubahan mana yang hampir selalu layak dilakukan.

Dua aturan mengalir di sepanjang bab ini. Pertama, program yang lebih cepat tetap harus menghitung jawaban yang sama - setiap benchmark di sini mempertahankan assertion-nya. Kedua, angka dari satu run adalah noise: waktu bervariasi menurut mesin, build dan cuaca, jadi buku ini tidak pernah menjanjikan percepatan spesifik, hanya cara menemukannya sendiri.

## Dasarnya

### Micro-benchmark

Stopwatch, loop, dan iterasi cukup banyak agar noise timer hilang:

```v no_run
import time

fn sum_slice(s []int) int {
	mut total := 0
	for v in s {
		total += v
	}
	return total
}

fn bench(iters int) (i64, int) {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	mut sw := time.new_stopwatch()
	mut last := 0
	for _ in 0 .. iters {
		last = sum_slice(data)
	}
	elapsed := sw.elapsed().nanoseconds()
	return elapsed, last
}

fn main() {
	iters := 200000
	elapsed_ns, last := bench(iters)
	println('${iters} iterations in ${elapsed_ns} ns')
	println('${f64(elapsed_ns) / 200000.0:.1f} ns per call, result ${last}')
}
```

`time.new_stopwatch()` memulai jam, dan `sw.elapsed()` mengembalikan `time.Duration` dengan aksesor `nanoseconds()`, `microseconds()` dan `milliseconds()`. Blok ini `v no_run` karena outputnya data waktu - jalankan sendiri, beberapa kali.

Jalankan beberapa kali dan ambil angka terbaik alih-alih rata-rata: noise hanya menambah waktu, jadi minimum adalah yang paling dekat dengan kebenaran.

### Build lebih penting daripada kodenya

Kemenangan terbesar tunggal biasanya build rilis:

```bash
v -prod -o bench bench.v
```

Knob kedua yang lebih kecil adalah garbage collector, dipilih dengan `-gc`. Default-nya Boehm dengan mode standarnya; `v help build-c` mencantumkan variannya:

| Mode | Kata help-nya |
|---|---|
| (default) `-gc boehm` | Garbage collector default |
| `-gc boehm_full` / `boehm_full_opt` | Koleksi penuh, opsional teroptimasi |
| `-gc boehm_incr` / `boehm_incr_opt` | Inkremental/generasional, opsional teroptimasi |
| `-gc boehm_leak` | Mode deteksi kebocoran, untuk debugging |
| `-gc none` | Tanpa garbage collector sama sekali |

Bandingkan angka yang Anda dapat, dalam urutan itu, sebelum menyentuh satu baris kode:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

### Pertahankan assertion

Benchmark yang menghitung jawaban salah dengan cepat tidak ada gunanya. Setiap contoh yang membandingkan dua implementasi diakhiri `assert`:

```v
import strings

fn main() {
	mut slow := ''
	mut fast := strings.new_builder(64)
	for i in 0 .. 100 {
		slow += '${i},'
		fast.write_string('${i},')
	}
	assert slow == fast.str()
	println('both produce ${slow.len} chars')
}
```
```output
both produce 290 chars
```

## Menyelam lebih dalam

### Ke mana waktu biasanya pergi

Empat hal menyumbang sebagian besar jalur lambat di program V:

1. **Alokasi di dalam loop.** Setiap `s += 'x'`, setiap literal array di dalam loop, dan setiap interpolasi string yang ditandai kompiler mengalokasi.
2. **Salinan yang diteruskan tanpa sengaja.** Struct besar yang diberikan tanpa `&` disalin di setiap pemanggilan.
3. **Pencarian yang linear padahal bisa lookup.** Key map adalah pencarian hash; pemindaian slice adalah `O(n)`.
4. **Koleksi yang dibangun ulang setiap dipakai.** Mengurutkan slice yang sama dua kali, mem-parse file yang sama berulang.

### String: `+=` versus `strings.Builder`

`slow += part` bisa mengalokasikan buffer baru dan menyalin isi lama di setiap iterasi. `strings.Builder` menumbuhkan satu buffer saja:

```v no_run
import strings
import time

fn main() {
	sw := time.new_stopwatch()
	mut slow := ''
	for i in 0 .. 20000 {
		slow += '${i},'
	}
	slow_time := sw.elapsed().nanoseconds()

	sw2 := time.new_stopwatch()
	mut b := strings.new_builder(64)
	for i in 0 .. 20000 {
		b.write_string('${i},')
	}
	fast := b.str()
	fast_time := sw2.elapsed().nanoseconds()

	println('+=      ${slow_time} ns')
	println('builder ${fast_time} ns')
	assert fast.len == slow.len
}
```

`strings.new_builder(cap)` menerima kapasitas awal, `write_string` menambahkan, dan `str()` mengembalikan string yang selesai. Bentuk yang sama berlaku untuk array.

### Slice dan kapasitas

Array bertumbuh dengan realokasi dan penyalinan ketika kapasitasnya habis. Menyediakan ruang di awal mengubah banyak realokasi kecil menjadi satu:

```v
fn main() {
	mut arr := []int{cap: 4}
	println('${arr.len} ${arr.cap}')
	for i in 0 .. 4 {
		arr << i
	}
	println('${arr.len} ${arr.cap}')
	arr << 4
	println('${arr.len} ${arr.cap}')
}
```
```output
0 4
4 4
5 8
```

`len` adalah berapa elemen yang tersimpan; `cap` adalah berapa yang muat sebelum buffer harus bertumbuh. `[]T{cap: n}` menyediakan ruang tanpa mengubah `len`. Pakai ketika ukuran akhirnya diketahui - membangun daftar 10.000 record sebaiknya menyediakan ruang 10.000.

### Referensi alih-alih salinan

Struct beberapa puluh byte murah disalin; struct yang menyimpan array, map, atau string panjang tidak. Meneruskan referensi menjaga pemanggilan tetap murah tanpa melepaskan immutability:

```v
struct Report {
mut:
	lines []string
}

fn (mut r Report) add(line string) {
	r.lines << line
}

fn describe(r &Report) string {
	return '${r.lines.len} lines'
}

fn main() {
	mut r := Report{}
	for i in 0 .. 3 {
		r.add('line ${i}')
	}
	println(describe(&r))
	assert r.lines.len == 3
}
```
```output
3 lines
```

`&Report` bersifat read-only: yang dipanggil tidak bisa mengubah nilai pemanggil, jadi salinannya hilang tanpa risiko mutabilitas. Receiver `mut` adalah separuh lainnya - ia juga diteruskan sebagai referensi, itulah sebabnya `add` tidak menyalin slice di setiap pemanggilan.

### Algoritma dulu

Pencarian map menggantikan pemindaian linear ketika koleksinya besar:

```v
fn find_linear(haystack []int, needle int) bool {
	for v in haystack {
		if v == needle {
			return true
		}
	}
	return false
}

fn find_map(haystack []int, needle int) bool {
	mut set := map[int]bool{}
	for v in haystack {
		set[v] = true
	}
	return needle in set
}

fn main() {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	println(find_linear(data, 8))
	println(find_map(data, 8))
	println(find_linear(data, 99))
	println(find_map(data, 99))
}
```
```output
true
true
false
false
```

Versi map membayar untuk membangun map sekali lalu menjawab dalam waktu konstan; versi linear membayar per query. Untuk satu pencarian pemindaian menang, untuk banyak pencarian map menang - persis keputusan yang seharusnya diselesaikan pengukuran, bukan firasat.

### Biarkan kompiler membantu

`-warn-about-allocs` memperingatkan tentang alokasi yang tidak terlihat di sumber: inisialisasi array, interpolasi string, penggabungan string, cast ke interface, dan variabel lokal yang dipindah ke heap karena alamatnya keluar:

```bash
v -warn-about-allocs main.v
```

Baca daftarnya sekali sebelum rilis; setiap peringatan menyebut baris dan jenisnya (`allocation (array initialization)`, `allocation (string interpolation)`), dan banyak yang tidak berbahaya. Intinya adalah melihat yang berada di dalam loop.

`-profile file.txt` menulis profil per fungsi setelah program berjalan. Setiap baris berisi jumlah panggilan, waktu total, rata-rata per panggilan dan nama fungsi, diurutkan berdasarkan nama:

```bash
v -profile profile.txt main.v
```

Bacalah berdasarkan waktu total, bukan rata-rata: fungsi yang menghabiskan waktu total terbanyak adalah yang layak dikerjakan. Profiler tidak thread-safe, jadi perlakukan profil program konkuren dengan curiga. `-profile -` menulis ke stdout, dan `-profile-fns a,b` membatasi laporan ke fungsi terpilih dan fungsi yang dipanggilnya.

### Atribut yang membantu - dengan hati-hati

Dua atribut layak diketahui:

```v
@[inline]
fn add(a int, b int) int {
	return a + b
}

@[direct_array_access]
fn third(arr []int) int {
	return arr[2]
}
```

`@[inline]` meminta kompiler meng-inline fungsi kecil. `@[direct_array_access]` mematikan pemeriksaan batas di dalam fungsi itu, itulah sebabnya ia hanya boleh berisi kode yang terbukti tetap dalam rentang. Flag `-no-bounds-checking` kompiler melakukan hal yang sama secara global, dan teks help-nya mencatat dampak performa pemeriksaan batas biasanya di bawah 3% - jadi ini upaya terakhir setelah profiling, bukan langkah pertama.

### Benchmark secara jujur

- Lakukan pemanasan, lalu ukur: iterasi pertama membayar cache dan setup malas.
- Tetapkan inputnya; benchmark yang mengubah datanya antar run mengukur datanya.
- Ukur pekerjaannya, bukan setup-nya: mulai stopwatch setelah membangun input.
- Bandingkan mode build yang sama dan mesin yang sama.
- Pertahankan assertion di program yang diukur.
- Jika sebuah perubahan tidak muncul di luar noise, ia tidak terjadi.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Mengukur build debug | Angkanya menggambarkan biner yang salah | Bandingkan build `-prod` |
| Satu run, satu angka | Noise yang menentukan "pemenang" | Jalankan beberapa kali, ambil terbaik |
| Menyertakan setup di wilayah yang diukur | Parsing menenggelamkan kode yang diuji | Mulai stopwatch setelah setup |
| Benchmark tanpa assertion | Jawaban cepat tapi salah | `assert` hasilnya |
| `arr.len` dipakai sebagai kapasitas | Realokasi yang tidak Anda duga | Sediakan ruang dengan `[]T{cap: n}` |
| Mengoptimalkan sebelum profiling | Waktu terbuang di kode dingin | `-profile`, lalu kerjakan puncaknya |
| `-prod` dengan TinyCC | `tcc is not allowed with -prod` | Pakai gcc atau clang |
| `@[direct_array_access]` pada kode tidak aman | Akses di luar batas tidak lagi tertangkap | Verifikasi indeksnya sendiri |

## Referensi

| Item | Arti |
|---|---|
| `time.new_stopwatch()` | Mulai timer |
| `sw.elapsed()` | Sebuah `time.Duration` |
| `d.nanoseconds()` / `milliseconds()` | Aksesor durasi |
| `strings.new_builder(cap)` | Buffer string yang bisa bertumbuh |
| `b.write_string(s)` / `b.str()` | Tambahkan / selesaikan |
| `[]T{cap: n}` | Array dengan kapasitas yang disediakan |
| `-prod` | Build rilis |
| `-gc none` | Tanpa garbage collector |
| `-profile file.txt` | Profil per fungsi |
| `-profile-fns a,b` | Batasi profiling ke fungsi tertentu |
| `-warn-about-allocs` | Peringatkan di tempat kode mengalokasi |
| `-no-bounds-checking` | Matikan pemeriksaan batas secara global |
| `@[inline]` | Sarankan inlining |
| `@[direct_array_access]` | Tanpa pemeriksaan batas di fungsi itu |

## Latihan

1. Benchmark pencarian linear pada slice, lalu pekerjaan yang sama dengan map, dan bandingkan - pada ukuran input berapa map menang?
2. Tulis ulang loop `s += part` dengan `strings.Builder` dan pastikan hasilnya identik dengan `assert`.
3. Jalankan `v -profile out.txt` pada program Anda dan sebutkan tiga fungsi dengan waktu total tertinggi.
