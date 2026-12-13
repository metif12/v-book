# Bab 7: Modul dan Paket

Program bertumbuh dengan dipecah. V melakukannya dengan modul: modul adalah direktori
file `.v` dengan satu namespace bersama, dan `import` adalah satu-satunya cara satu modul
menjangkau modul lain. Bab ini membahas aturan tata letaknya, apa yang diekspos sebuah modul
ke pengimpor-nya, dan bagaimana paket berpindah antar mesin dengan VPM.

## Dasarnya

Modul adalah folder. `main.v` di akar proyek adalah modul `main`, dan
setiap subfolder bisa menjadi modulnya sendiri:

```
my_project/
├── v.mod
├── main.v
└── math/
    └── math.v
```

```v ignore
// math/math.v
module math

pub fn add(a int, b int) int {
    return a + b
}
```

```v ignore
// main.v
import math

fn main() {
    println(math.add(2, 3))
}
```

Nama import adalah nama folder, dan `pub` yang membuat `add` bisa dipanggil dari
luar. Semua yang tanpa `pub` tetap di dalam modulnya.

Mekanisme yang sama menjangkau standard library:

```v
import math

fn main() {
    println(math.sqrt(144))
    println(math.min(3, 5))
}
```
```output
12.0
3
```

Modul juga bisa datang dari VPM, registri paket V. `v install` menaruh
paket ke folder modul global dan import-nya terlihat identik:

```bash
v install PACKAGE
```

## Tiga bagiannya

| Halaman | Pertanyaan yang dijawabnya |
|---|---|
| [Sistem Modul](ch07-01-module-system.md) | Bagaimana file dan folder diorganisir menjadi modul, dan bagaimana `import` diselesaikan? |
| [Visibilitas](ch07-02-visibility.md) | Apa yang bisa dilihat dan dipakai modul lain? |
| [VPM](ch07-03-vpm.md) | Bagaimana paket dipasang, ditautkan, diperbarui dan dihapus? |

## Menyelam lebih dalam

- **Modul adalah namespace, bukan file.** Setiap file `.v` dalam satu direktori
  berbagi namespace yang sama, jadi memecah modul menjadi beberapa file tidak
  mengubah apa pun bagi pengimpor.
- **Import berlaku per file.** Dua file dalam modul yang sama masing-masing butuh
  `import` sendiri sebelum bisa memakai modul lain.
- **Default-nya privat.** Fungsi, konstanta, tipe dan field
  tersembunyi sampai ditandai `pub`, dan field struct punya visibilitas sendiri
  yang terpisah dari struct-nya.
- **Paket adalah modul.** VPM tidak memperkenalkan jenis dependensi
  kedua; ia hanya menaruh modul di tempat yang bisa ditemukan jalur pencarian import.
- **`v.mod` mendeskripsikan proyek.** Ia menamai proyek dan mendaftar
  dependensinya; `v.mod.lock` mencatat versi hasil resolusi yang persis.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Folder dan deklarasi `module` tidak cocok | `bad module definition` | Samakan namanya |
| `v run main.v` padahal helper ada di file lain | `unknown function` | `v run .` |
| Lupa `pub` | `function ... is private` | Ekspor |
| Meng-import paket yang belum dipasang | `cannot import module ... (not found)` | `v install PACKAGE` |
| Memakai ulang nama modul standard library | Konflik tipe di level C | Pilih nama yang unik |

## Referensi

| Perintah | Tujuan |
|---|---|
| `v run .` | Bangun dan jalankan modul saat ini |
| `v run file.v` | Bangun dan jalankan satu file |
| `v doc MODULE` | Cetak API publik sebuah modul |
| `v install PACKAGE` | Pasang sebuah paket |
| `v search TERM` | Cari di VPM |
| `v mod why MODULE` | Tunjukkan rantai import sebuah modul |

## Latihan

1. Pecah program kecil menjadi `main.v` plus modul `tools/` dengan satu fungsi
   publik dan satu helper privat.
2. Tandai sebuah struct `pub` tetapi biarkan field-nya privat. Dari modul lain, coba
   baca sebuah field lalu tambahkan metode publik yang melakukannya untuk Anda.
3. Pasang paket dari VPM dan import. Lalu jalankan `v list` dan `v why` untuk
   melihat bagaimana proyek mengetahuinya.

## Berikutnya

[Sistem Modul](ch07-01-module-system.md)
