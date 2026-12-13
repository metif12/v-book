# Roadmap V

Sebuah jalur melalui buku ini, dari `println` pertama hingga program yang layak Anda tunjukkan kepada orang lain. Setiap langkah menyebutkan bab yang mengajarkannya, jadi roadmap dan buku dapat dibaca bersamaan.

## Apa yang dibangun seorang developer V

V adalah bahasa terkompilasi bertipe statis untuk perangkat lunak yang mudah dipelihara, dengan standard library yang mencakup sebagian besar kebutuhan sebuah program. V mengompilasi ke C, sehingga binernya secepat C dan tidak memiliki runtime yang perlu dipasang. Developer memakainya untuk alat command-line, layanan web, utilitas lintas platform, dan perangkat lunak yang harus berbicara dengan C — driver, kernel, grafis, embedded.

Perannya sebagian besar adalah pekerjaan bahasa terkompilasi pada umumnya: tulis kode, jaga strukturnya sederhana, uji, profil, kirim satu biner. Yang berbeda di V adalah betapa sedikitnya lapisan antara niat dan kode mesin.

## Jalurnya

Lalui tahapan-tahapan secara berurutan. Setiap tahap berakhir dengan sesuatu yang bisa Anda jalankan.


```roadmap
Stage 1 — The language
  Install V and run your first program | ch01-01-installation
  Read a program out loud | ch01-02-hello-world
  Set up the workflow: v fmt and v test | ch02-building-a-project
  Learn the core concepts | ch03-common-concepts
  Model data with structs, enums and match | ch05-structs
  Split a program into modules | ch07-modules-and-packages
Stage 2 — Data and errors
  Arrays, maps and the methods that replace loops | ch08-collections
  ?T for a value that may not exist, !T for one that can fail | ch09-error-handling
  Stack, heap and the GC modes | ch04-ownership-and-memory
Stage 3 — Build something a stranger can use
  Tests first: _test.v and assert | ch11-testing
  Ship a command-line tool | ch12-io-project
  Closures, map, filter and sort with a comparator | ch13-functional-features
  Goroutines, channels and shared state | ch14-concurrency
  Routes, JSON, templates, middleware, static files | ch15-veb-web-framework
  Call C, and let C call you | ch16-c-interop
  Store data in SQL with the ORM | ch23-orm
Stage 4 — Go deeper
  Generics and comptime | ch17-advanced-features
  What the compiler checks, and what it cannot prove | ch24-formal-verification
  GC modes, autofree and what a profile says | ch18-memory-management
  Measure: stopwatches and v -profile | ch22-performance-and-benchmarking
  The toolchain: v -check, v clean, v doctor | ch19-tooling
  Cross-compile and ship one binary | ch21-cross-compilation-and-deployment
  A whole application | ch20-final-project
```


## Pilih jalur

Tahapan di atas berlaku untuk setiap program V. Apa yang Anda bangun selanjutnya bergantung pada tujuan Anda memakai V, dan setiap jalur memakai bagian buku yang berbeda.

| Jalur | Yang dibutuhkan | Di mana di buku ini |
|-------|---------------|--------------------|
| Alat CLI | modul `os`, argumen, kode keluar, tes | [Proyek I/O](ch12-io-project.md), [Testing](ch11-testing.md) |
| Layanan web | veb, JSON, SQL | [Veb](ch15-veb-web-framework.md), [ORM](ch23-orm.md) |
| Sistem dan level rendah | memori, unsafe, C interop | [Interop C](ch16-c-interop.md), [Manajemen Memori](ch18-memory-management.md) |
| Grafis dan game | `gg`, `sokol`, modul UI | [Fitur Lanjutan](ch17-advanced-features.md) |
| Skrip dan otomasi | `.vsh`, `os.exec`, `os.system` | [Tooling](ch19-tooling.md) |
| Kompiler dan metaprogramming | comptime `$for`, `$if`, reflection | [Fitur Lanjutan](ch17-advanced-features.md), [Generics](ch10-generics.md) |

## Proyek, menurut tingkat kesulitan

1. **Penghitung kata** — masukan berupa file, keluaran berupa tabel. Tahap 3.
2. **API JSON dengan veb dan SQLite** — rute, persistensi, penanganan error.
   Tahap 3.
3. **Generator situs statis** — masukan Markdown, keluaran HTML, CLI di sekelilingnya. Buku ini adalah salah satunya.
4. **Server chat** — goroutine, channel, satu port.
5. **Harness benchmark** — stopwatch, `v -profile`, dan laporan yang layak Anda tunjukkan. Tahap 4.

## Pertanyaan yang sering diajukan

**Apakah V dipakai di produksi?** V masih pra-1.0 dan bahasanya stabil, tetapi perubahan yang memutus kompatibilitas masih terjadi sebelum pembekuan 1.0, dan standard library bertumbuh setelahnya tanpa memutus kompatibilitas. Pin sebuah versi jika Anda bergantung padanya, dan bersiaplah membaca changelog.

**Apa keunggulan V sebenarnya?** Program cepat dengan biner kecil, kode yang tetap mudah dibaca, dan pemanggilan C. Jika sebuah proyek adalah alat command-line, layanan, atau bagian mesin yang harus berbicara dengan library C yang sudah ada, di situlah V paling unggul.

**Bisakah saya memakai V untuk <hal>?** Ada aplikasi veb, UI terminal, program grafis, dan komponen sistem operasi yang ditulis dalam V. Yang belum ada adalah ekosistem paket yang dalam: standard library sudah mencakup banyak hal, dan VPM masih kecil, jadi sisihkan waktu untuk kode yang biasanya tinggal Anda pasang.

**Berapa lama buku ini dibutuhkan?** Dokumentasi V dirancang untuk dibaca dalam satu akhir pekan; buku ini melangkah lebih jauh, dengan lebih banyak contoh dan alasan di baliknya. Membaca dan menjalankan setiap bab adalah kerja beberapa malam, bukan beberapa jam.
