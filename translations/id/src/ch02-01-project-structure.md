# Struktur Proyek

Proyek V adalah sebuah direktori. V mengompilasi file `.v` di dalamnya, menemukan modul di subdirektorinya, dan membaca `v.mod` di akar ketika perlu mengetahui nama dan dependensi proyek.

## Proyek terkecil

```
my_project/
├── v.mod
└── main.v
```

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

`module main` menyatakan file ini bagian dari modul executable; `fn main()` adalah titik masuknya. Dari dalam folder, `v run .` membangun dan menjalankannya.

## Modul adalah direktori

Subdirektori adalah modul, dan `module <name>` harus cocok dengan nama direktorinya:

```
my_project/
├── main.v
├── math/
│   └── vector.v     // module math
└── text/
    └── wrap.v       // module text
```

```v ignore
import math

fn main() {
    println(math.add(2, 3))
}
```

Standard library V sendiri mengikuti aturan yang sama: `vlib/os/` adalah `module os`. Path pencarian modul adalah folder proyek dulu, lalu `vlib`, lalu folder modul global - itulah sebabnya modul lokal menutupi paket terpasang dengan nama yang sama.

## v.mod

Manifest di akar proyek. Opsional untuk satu file, dan berguna untuk apa pun yang dipublikasikan atau bergantung pada paket - lihat [v.mod](ch02-02-vmod.md).

## Test berada di samping kode

File yang berakhiran `_test.v` termasuk modul yang sama dan dijalankan oleh `v test .`:

```
my_project/
├── math/
│   ├── vector.v
│   └── vector_test.v
```

## Membuat proyek

```bash
v init
```

`v init` menyiapkan kerangka proyek di direktori saat ini (ia mengajukan beberapa pertanyaan): `main.v` berisi Hello World, `v.mod` bernama sesuai folder, dan `.gitignore`. `v new my_project` melakukan hal yang sama di folder baru. Tambahkan `--agents-md` jika Anda juga ingin `AGENTS.md` untuk agen coding AI.

## Contoh nyata: buku ini

```
v-book/
├── v.mod                # the project manifest
├── src/                 # the book's Markdown pages
├── site/                # the site generator (V)
├── tools/               # CI gates (V scripts)
├── static/              # CSS, JS, images
└── translations/        # 16 translated editions
```

`v run site` menjalankan generator di `site/`, yang merupakan folder berisi `main.v` seperti proyek runnable lainnya.

## Menyelam lebih dalam

- `v run <dir>` menjalankan `main.v` sebuah direktori - `v run .` untuk direktori saat ini.
- Hanya file di direktori yang sama yang berbagi modul; import melintasi direktori.
- Kode khusus platform berada di file `*_windows.v`, `*_linux.v` - V memilih yang tepat secara otomatis.
- Skrip berekstensi `.vsh` adalah alat yang bisa dijalankan, bukan modul proyek - begitulah cara `tools/code_check.vsh` bekerja.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `module foo` di direktori bernama `bar` | Import tidak menemukan apa pun | Ganti nama direktori atau modulnya |
| Dua fungsi `main` dalam satu modul | Compile error | Satu titik masuk per program |
| Menjalankan `v run` di dalam subdirektori | Folder itu dibangun sendiri dan gagal jika tidak punya titik masuk | Jalankan dari akar proyek |

## Latihan

1. Buat proyek dengan `v init`, tambahkan modul `greet/` dan import dari `main.v`.
2. Jalankan `v run .` dari akar, lalu dari dalam `greet/`, dan bandingkan.
3. Di mana `v test .` mencari test?

## Berikutnya

[v.mod](ch02-02-vmod.md)
