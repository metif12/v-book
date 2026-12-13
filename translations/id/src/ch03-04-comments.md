# Komentar

Kode menjelaskan dirinya sekali, kepada orang yang menulisnya. Komentar menjelaskannya lagi nanti, kepada seseorang yang membacanya tanpa konteks. Sintaks komentar V minimal, dan konvensi di bawah ini adalah yang diikuti standard library.

## Komentar baris

`//` memulai komentar yang berjalan sampai akhir baris:

```v
fn main() {
	// The discount applies to orders over the threshold.
	threshold := 100
	order := 120
	if order > threshold {
		println('Discount applies')
	}
}
```
```output
Discount applies
```

V tidak punya komentar blok. Komentar yang panjangnya empat baris adalah petunjuk bahwa kode perlu diganti nama, atau penjelasannya lebih tepat berada di README.

## Komentar dokumentasi

Komentar `//` yang diletakkan tepat di atas sebuah deklarasi adalah dokumentasinya. `v doc` dan `v missdoc` membacanya, dan itulah yang ditampilkan editor saat hover:

```v
// norm returns the Euclidean length of a point.
fn norm(x f64, y f64) f64 {
	return (x * x + y * y) ** 0.5
}

fn main() {
	println(norm(3, 4))
	assert norm(3, 4) == 5.0
}
```
```output
5.0
```

Komentar dokumentasi dimulai dengan nama hal yang didokumentasikannya, dalam bentuk orang ketiga present tense: "returns", bukan "Return". Mereka menjelaskan apa yang didapat pemanggil, bukan bagaimana fungsi bekerja di dalam.

Sebuah modul punya satu komentar dokumentasi, di atas file, setelah baris `module`:

```v
// Package shapes is this chapter's example, and it computes areas.
module main

// area returns the area of a circle of radius r.
fn area(r f64) f64 {
	return 3.14159 * r * r
}

fn main() {
	println('${area(2):.2f}')
}
```
```output
12.57
```

Komentar modul berada di antara baris `module` dan deklarasi pertama, dan menjelaskan modul secara keseluruhan, bukan satu fungsi tertentu.

> **Catatan**
> Dalam file `module main`, komentar dokumentasi di atas `fn main` adalah deskripsi program itu sendiri, jadi jaga tetap satu kalimat.

## Menandai pekerjaan yang belum selesai

Komentar `TODO` atau `FIXME` adalah catatan untuk pembaca berikutnya, dan editor menggarisbawahinya:

```v
fn main() {
	// TODO: move this constant into the config module.
	limit := 50
	// FIXME: overflow for very large batches.
	mut total := 0
	for i in 1 .. limit {
		total += i
	}
	println(total)
}
```
```output
1225
```

Taruh di samping baris yang dijelaskannya, dan sertakan alasannya — "TODO: support negative widths (#42)" adalah tugas, "TODO" hanyalah hiasan.

## Komentar yang layak ada

Komentar yang berguna menjelaskan mengapa, karena kode sudah menjelaskan apa:

```v
fn main() {
	// A retry delay that grows with the attempt keeps the service from
	// hammering a dependency that is already struggling.
	for attempt in 1 .. 5 {
		delay_ms := 100 * (1 << (attempt - 1))
		println('attempt ${attempt} waits ${delay_ms} ms')
	}
}
```
```output
attempt 1 waits 100 ms
attempt 2 waits 200 ms
attempt 3 waits 400 ms
attempt 4 waits 800 ms
```

Pembaca berikutnya bisa melihat bahwa delay-nya berlipat dua. Mereka tidak bisa melihat bahwa itu memang disengaja.

## Latihan

1. Ambil komentar yang mengulang kode (`i++ // increment i`) dan hapus. Ulangi sampai tidak ada yang mengulang kode.
2. Tulis komentar dokumentasi untuk fungsi yang Anda tulis sebelumnya, dengan gaya yang diharapkan `v doc`.
3. Jalankan `v doc` pada modul milik Anda dan periksa bahwa setiap deklarasi yang diekspor punya komentar.
