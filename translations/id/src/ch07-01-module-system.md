# Sistem Modul

Program V adalah sekumpulan modul. Modul adalah direktori file `.v` yang
berbagi satu namespace: setiap deklarasi di direktori itu melihat setiap deklarasi lain,
di file mana pun ia berada. Import menghubungkan modul, dan nama modul itulah yang Anda tulis sebelum titik.

Desain itu sebabnya proyek V tetap mudah dibaca saat bertumbuh. Anda memecah kode ke
folder berdasarkan tanggung jawab, setiap folder mendapat satu namespace, dan file hanya bisa
menjangkau folder lain melalui `import` eksplisit.

## Dasarnya

### Program adalah modul

Setiap file `.v` termasuk sebuah modul. Titik masuknya adalah `fn main()` di
modul `main`, dan file tanpa deklarasi modul adalah bagian dari `main`:

```v
fn main() {
    println('hello from module main')
}
```
```output
hello from module main
```

Menulis deklarasinya secara eksplisit juga boleh, dan berguna ketika sebuah file tidak
jelas merupakan titik masuk:

```v
module main

fn main() {
    println('explicit module main')
}
```
```output
explicit module main
```

### Meng-import modul

`import` membawa modul lain ke dalam file. Anda lalu memanggil deklarasi publiknya
melalui nama modul:

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.max(2, 7))
}
```
```output
4.0
7
```

Import berlaku per file, bukan per proyek. File lain dalam modul yang sama harus
menulis `import` sendiri jika ingin memakai `math` juga.

### Modul Anda sendiri

Modul hanyalah direktori di samping kode Anda:

```
my_project/
├── v.mod
├── main.v
└── calc/
    ├── calc.v
    └── extra.v
```

`calc/calc.v` mendeklarasikan modulnya dan menandai apa yang boleh dipakai dari luar dengan
`pub`:

```v ignore
module calc

pub const version = '1.0'

pub fn add(a int, b int) int {
    return a + b
}

fn secret() int {
    return 42
}
```

`calc/extra.v` adalah file kedua dalam modul yang sama. Ia berbagi namespace, jadi
ia memanggil `add` dan `secret` tanpa meng-import apa pun:

```v ignore
module calc

pub fn double(x int) int {
    return add(x, x)
}

pub fn answer() int {
    return secret()
}
```

`main.v` meng-import direktori itu dengan nama modulnya:

```v ignore
import calc

fn main() {
    println(calc.add(2, 3))
    println(calc.double(4))
    println(calc.answer())
    println(calc.version)
}
```

### Menjalankan proyek

Ada dua perintah berbeda, dan perbedaannya penting:

```bash
v run .          # compile every .v file in the main module directory
v run main.v     # compile just this file
```

`v run .` adalah perintah proyek. Jika `main.v` memanggil helper yang ada di
`util.v`, hanya `v run .` yang melihatnya; `v run main.v` melaporkan `unknown function:
helper`. Pakai `v run .` saat mengembangkan program multi-file.

### Import selektif dan alias

Import penuh bukan satu-satunya bentuk. Kurung kurawal membawa nama tertentu ke
scope, dan `as` mengganti nama modul:

```v
import math as m

fn main() {
    println(m.abs(-3))
}
```
```output
3
```

```v
import math { max, min }

fn main() {
    println(max(2, 7))
    println(min(2, 7))
}
```
```output
7
2
```

Import selektif tetap import modul - kompiler memeriksa bahwa setiap
nama yang Anda daftar ada dan bersifat publik.

### Submodul

Direktori di dalam direktori modul adalah submodul. Nama modulnya adalah nama
direktorinya sendiri, dan path import menggabungkannya dengan titik:

```
shapes/
├── shapes.v          module shapes
└── circle/
    └── circle.v      module circle
```

```v ignore
// shapes/circle/circle.v
module circle

import math

pub fn area(r f64) f64 {
    return math.pi * r * r
}

pub fn name() string {
    return 'circle'
}
```

```v ignore
// main.v
import shapes.circle

fn main() {
    println(circle.area(2))
    println(circle.name())
}
```

Path import-nya `shapes.circle`, tetapi nama yang Anda panggil adalah segmen terakhir:
`circle.area`, bukan `shapes.circle.area`.

### v.mod

`v.mod` menandai akar sebuah proyek dan mendeskripsikannya:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Build biasa tidak membutuhkannya - `v run .` mengompilasi folder tanpanya -
tetapi VPM, `v link` dan resolusi dependensi membacanya, jadi setiap proyek yang akan
dibagikan atau dipasang sebaiknya memilikinya. Daftar `dependencies` adalah yang
dipasang `v install` tanpa argumen.

### Inisialisasi modul

Modul boleh mendeklarasikan `fn init()`. Ia berjalan sekali saat modul di-import,
sebelum `main`:

```v ignore
// db/db.v
module db

fn init() {
    println('db ready')
}

pub fn connect() string {
    return 'connected'
}
```

Jaga `init` tetap kecil. Ia berjalan sebagai efek samping sebuah import, yang membuatnya tempat buruk
untuk pekerjaan yang mungkin tidak diharapkan pemanggil.

## Menyelam lebih dalam

- **Satu namespace per modul.** Semua file dalam satu direktori berbaginya. Urutan file
  tidak penting, dan helper privat di `calc.v` bisa dipanggil dari
  `extra.v`.
- **Nama modul harus sama dengan nama direktori.** Direktori `calc` yang
  filenya menulis `module maths` gagal dengan `bad module definition: main.v imports
  module "calc" but calc/calc.v is defined as module 'maths'`.
- **Jalur pencarian** adalah folder proyek, `vlib` (standard library), dan
  folder modul global (VMODULES). Itulah sebabnya `import math` menemukan
  standard library sementara `import calc` menemukan folder Anda.
- **Konstanta lokasi saat kompilasi.** `@MOD` adalah nama modul saat ini dan
  `@FILE` path file saat ini:

  ```v
  fn main() {
      println(@MOD)
  }
  ```
```output
main
```

  Di modul library `@MOD` mencetak nama modul itu; di program ia mencetak
  `main`.
- **Dokumentasi mengikuti visibilitas.** `v doc calc` mencetak API publik modul -
  konstanta, fungsi, tipe dan metode yang `pub` - yang menjadikannya cara cepat
  meninjau apa yang sebenarnya diekspos sebuah modul.
- **Jangan memakai ulang nama standard library.** Modul lokal bernama `math`
  bentrok dengan `vlib/math` di level C (`conflicting types for 'math__abs'`).
  Pilih nama yang khas proyek Anda.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `module maths` di direktori bernama `calc` | `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` | Samakan nama modul dengan nama direktori |
| `v run main.v` padahal helper ada di `util.v` | `unknown function: helper` | Pakai `v run .` |
| Meng-import modul dan tidak pernah memakainya | Peringatan: `module 'os' is imported but never used` | Hapus import-nya, atau tulis `import os as _` |
| Menamai modul seperti modul standard library | Konflik tipe di level C saat build | Pilih nama modul yang unik |
| Memanggil `shapes.circle.area()` untuk `import shapes.circle` | `unknown function` pada `shapes` | Panggil `circle.area()` |
| Lupa `pub` pada fungsi yang di-import | `function ... is private` | Tandai deklarasinya `pub` |

## Referensi

| Bentuk | Arti |
|---|---|
| `module name` | Deklarasikan modul file ini (opsional untuk `main`) |
| `import m` | Import modul `m`, panggil sebagai `m.fn()` |
| `import m { a, b }` | Import modul `m`, bawa `a` dan `b` ke scope |
| `import m as x` | Import modul `m`, panggil sebagai `x.fn()` |
| `import parent.child` | Import submodul, panggil sebagai `child.fn()` |
| `pub fn f()` | Ekspor fungsi ke modul lain |
| `pub const c = 1` | Ekspor konstanta |
| `pub struct S {}` | Ekspor tipe |
| `fn init()` | Berjalan sekali saat modul di-import |
| `@MOD` / `@FILE` | Nama modul / path file saat ini |
| `v run .` | Bangun dan jalankan modul main di direktori saat ini |
| `v run file.v` | Bangun dan jalankan satu file |
| `v doc m` | Cetak API publik modul `m` |

## Latihan

1. Buat modul `greet` dengan `pub fn hello(name string) string`, import dari
   `main.v`, dan jalankan proyek dengan `v run .`.
2. Pecah satu program menjadi dua file dalam modul yang sama: helper privat di
   `util.v` yang dipakai `main.v`. Pastikan bahwa `v run main.v` gagal dan `v run .`
   berhasil.
3. Tambahkan submodul `shapes/circle` dan import sebagai `shapes.circle`. Jelaskan
   mengapa pemanggilannya `circle.area(2)` dan bukan `shapes.circle.area(2)`.

## Berikutnya

[Visibilitas](ch07-02-visibility.md)
