# Starting Tasks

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

## Menggabungkan satu tugas dengan `spawn`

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

## Menunggu sekelompok tugas dengan `sync.WaitGroup`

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
