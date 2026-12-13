# Bab 24: Formal Verification dan V

## Apa itu formal verification

Testing menunjukkan bahwa sebuah properti berlaku untuk kasus-kasus yang Anda coba. Formal verification menunjukkan bahwa properti itu berlaku untuk **setiap** eksekusi, dengan menalar program sebagai objek matematis. Bahan-bahannya biasanya spesifikasi (precondition, postcondition, invarian), model semantik program, dan alat yang membuktikan spesifikasi itu terpenuhi - type checker, model checker, SMT solver atau proof assistant.

## Posisi V saat ini

V **tidak memiliki formal verifier**: tidak ada kontrak `requires`/`ensures`, tidak ada loop invariant, tidak ada integrasi SMT, tidak ada proof assistant. Yang dimilikinya adalah sekumpulan pemeriksaan yang menghilangkan seluruh kelas bug saat kompilasi - verifikasi ringan yang Anda dapat tanpa menulis pembuktian:

| Jaminan | Mekanisme |
|---|---|
| Setiap nilai punya tipe | Pengetikan statis, tanpa konversi implisit |
| Tanpa null dereference | Option `?T` |
| Kegagalan ditangani | Result `!T` |
| Himpunan tertutup ditangani | Tipe sum dan `match` yang lengkap |
| Tanpa use after move (opt-in) | `-ownership` |
| Kode spesifik tipe valid | `$if` dengan `$compile_error` |
| Invarian di batas | `assert` dan test |

## Kelengkapan

Enum plus `match` menjadikan kasus yang hilang compile error:

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

Tambahkan varian keempat dan fungsi ini berhenti dikompilasi sampai setiap `match` menanganinya. Itu pembuktian lewat konstruksi: kompiler menolak program yang tidak lengkap.

## Option alih-alih null

Sistem tipe memaksa kasus yang hilang ditangani:

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

Tidak ada cara memakai nilainya tanpa memutuskan arti `none`.

## Penjaga saat kompilasi

`$if` berjalan saat kompilasi, dan `$compile_error` mengubah kondisi yang dilanggar menjadi kegagalan build - bentuk kontrak sederhana pada kode generik:

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## Invarian dengan assert

`assert` menyatakan invarian yang harus berlaku di tempat ia ditulis. Ia diperiksa saat runtime (dan dihapus di build `-prod`), jadi ia mendokumentasikan dan menangkap bug di batas - ia tidak membuktikan invariannya.

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## Pemeriksaan kepemilikan

`v -ownership` adalah analisis statis opt-in yang menolak pemakaian nilai setelah dipindahkan - use-after-free yang tertangkap saat kompilasi:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

Lihat [Garbage Collection](ch04-02-garbage-collection.md) untuk mode-mode-nya.

## Merancang untuk verifikasi

- **Buat state ilegal tidak bisa direpresentasikan.** Utamakan tipe sum daripada struct penuh flag yang bisa saling bertentangan.
- **Validasi di batas, lalu percayai tipenya.** Parse input sekali menjadi tipe yang tidak mungkin salah.
- **Assert apa yang Anda yakini.** `assert` yang tidak pernah menyala adalah dokumentasi; yang menyala adalah bug yang ditemukan lebih awal.
- **Uji properti, bukan hanya contoh.** "Untuk setiap daftar, mengurutkan dua kali sama dengan mengurutkan sekali" menangkap lebih banyak daripada satu sampel.
- **Aktifkan checker yang Anda punya** (`-ownership`, `-race` untuk test konkurensi).

## Apa yang belum bisa dibuktikan V saat ini

- Kontrak fungsi dan loop invariant.
- Ketiadaan integer overflow - aritmetika membungkus diam-diam.
- Bebas data race - `-race` mendeteksi race saat runtime, ia tidak membuktikan ketiadaannya.
- Terminasi.

## Referensi

| Yang Anda inginkan | Yang diberikan V |
|---|---|
| Properti untuk semua nilai enum | `match` yang lengkap |
| Tanpa crash null | `?T` |
| Error yang ditangani | `!T` |
| Precondition saat kompilasi | `$if` + `$compile_error` |
| Invarian saat runtime | `assert` |
| Move yang diperiksa statis | `-ownership` |
| Race yang ditemukan saat testing | `-race` |

## Latihan

1. Tulis `match` atas enum tiga bentuk lalu tambahkan varian keempat - baca error kompilernya.
2. Tulis fungsi generik yang cabang `$else`-nya memanggil `$compile_error`, lalu coba instansiasi dengan `bool`.
3. Tambahkan `assert` ke fungsi yang menghitung maksimum, dan jelaskan input apa yang akan merusaknya.

## Berikutnya

[Lampiran A: Kata Kunci](appendix-a-keywords.md)
