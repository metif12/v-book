# Lampiran I: Sejarah V

Sebuah bahasa lebih mudah dipercaya ketika Anda tahu dari mana asalnya. Lampiran ini mengikuti V dari proyek sampingan pada 2019 hingga seri 0.5, dan menjelaskan keputusan-keputusan yang membentuk bahasa yang telah Anda pelajari - serta alasan di baliknya.

## Sebelum V: Volt

V tumbuh dari [Volt](https://volt-app.com/), klien desktop untuk layanan perpesanan yang sedang dibangun Alexander Medvednikov. Menulisnya dalam bahasa-bahasa yang tersedia saat itu berarti bergulat dengan sistem build, runtime, dan seremoni mereka, jadi ia mulai merancang bahasa yang cocok untuk pekerjaan itu: kecil, cepat dikompilasi, aman secara default, dan mampu berbicara dengan C. V awalnya dimaksudkan untuk penggunaan pribadi; setelah proyek itu disebut secara publik dan minat bertambah, proyeknya dibuka (lihat [artikel Wikipedia](https://en.wikipedia.org/wiki/V_(programming_language))).

Inspirasi yang dinyatakan bahasa ini adalah Go lebih dahulu, lalu Oberon, Swift, Rust, Kotlin, dan Python. Jika Anda mengenal Go, banyak bagian V akan terasa familier - [perbandingan](https://vlang.io/compare) di situs web membahas di mana V sengaja berbeda.

## Peluncuran publik

Repositori `vlang/v` dibuat pada **8 February 2019**. Rilis publik pertama, **v0.0.12**, hadir pada **20 June 2019**, di bawah lisensi MIT, dengan kompiler yang sudah bisa mengompilasi dirinya sendiri.

Bulan-bulan pertama menetapkan pola yang masih bertahan: bahasa kecil, kompiler *self-hosting*, dan irama rilis yang cepat. Changelog mencatat bahwa pada **0.1.7** (27 June 2019) semua kode C di kompiler dan `vlib` telah diganti dengan V, formatter resmi `vfmt` mulai diaktifkan, dan CI memeriksa bahwa V bisa mengompilasi dirinya sendiri dan lulus test-nya. **0.1.9** membawa dukungan Windows melalui MinGW-w64.

## Linimasa

| Tanggal | Tonggak |
|---|---|
| 2019-02-08 | repositori `vlang/v` dibuat |
| 2019-06-20 | rilis publik pertama (v0.0.12) |
| 2019-06/07 | 0.1.x - *self-hosting*, `vfmt`, CI, Windows via MinGW |
| 2020-12-22 | 0.2 |
| 2022-06-30 | 0.3 - generics, opsi GC, map dengan kunci non-string, iOS/Android |
| 2023-07-01 | 0.4 - coroutine, Option sebagai tipe kelas satu, struct anonim |
| 2024-12-22 | 0.4.9 |
| 2025-12-31 | 0.5 - rilis besar |
| 2026-03-09 | 0.5.1 |
| 2026-07-12 | 0.5.2 |
| 2026-12-05 | 0.5.3 - kompiler V3 menjadi default |

Tanggal-tanggalnya berasal dari rilis GitHub; catatan fiturnya dari `CHANGELOG.md` repositori V, yang mencatat setiap rilis sejak 0.1.7.

## Keputusan dan alasannya

### Mengompilasi ke C

Backend utama V menghasilkan C yang bisa dibaca dan membiarkan kompiler C sistem melakukan optimisasi. Keputusan tunggal itu membeli portabilitas ke setiap platform yang didukung toolchain C, penggunaan kembali kerja kompiler selama puluhan tahun, interop C tanpa jembatan, dan debugging yang mudah - Anda bisa membaca kode yang dihasilkan. Backend native (`-b native`, amd64 dan arm64) serta jalur JavaScript/WASM tumbuh di sampingnya, bukan menggantikannya.

### Tanpa null, tanpa exception

V tidak punya null di luar `unsafe`, dan tidak punya exception. Nilai yang hilang adalah `?T` (Option) dan kegagalan adalah `!T` (Result), dan kompiler mewajibkan keduanya ditangani. Alasannya adalah penalaran lokal: tanda tangan fungsi menyatakan apa yang bisa gagal, dan tidak ada yang membongkar stack di belakang Anda. Bab 9 mengajarkan model ini.

### Immutable secara default

Variabel, struct, dan argumen fungsi bersifat immutable kecuali ditandai `mut`. Biayanya adalah satu kata kunci; manfaatnya adalah sebagian besar program tidak bisa berubah di bawah Anda, yang membuat basis kode besar lebih mudah dipelihara dan konkurensi tidak begitu menakutkan.

### Manajemen memori sebagai spektrum

Daripada memilih satu model memori, V membiarkan Anda bergerak di sepanjang spektrum: GC tracing default untuk kemudahan, `-autofree` agar kompiler menyisipkan free (masih eksperimental), `-gc none` untuk kontrol manual, `-prealloc` untuk arena, dan pemeriksaan `-ownership` opsional untuk pemeriksaan move ala Rust. Alasannya adalah alat CLI, server web, dan kernel punya kebutuhan yang berbeda. Bab 18 membahas setiap mode.

### Bahasa kecil dengan satu gaya

`vfmt` adalah formatter resmi dan gayanya tepat satu. Bahasa kecil ditambah satu format berarti kode dari orang asing terlihat familier - tujuan kemudahan pemeliharaan dari halaman utama, diwujudkan sebagai alat.

### Kompiler V3

Keputusan besar terbaru adalah menulis ulang front end dan checker kompiler sebagai **V3**. Motivasinya adalah kecepatan dan memori: pengumuman proyek pada 2026 melaporkan AST datar yang memakai sekitar 15 kali lebih sedikit RAM, lalu kompiler yang bisa membangun dirinya sendiri, veb, pustaka grafis, dan bagian test suite yang terus bertambah. V3 menjadi default di Linux dan macOS pada August 2026 dan di setiap sistem operasi pada September 2026. V 0.5.3 mengirimkannya sebagai satu-satunya kompiler dan menghapus fallback kompatibilitas 0.5.2 serta flag `-new-compiler`.

### Tool sebagai bagian dari bahasa

V menyertakan formatter, test runner, generator dokumentasi, profiler, package manager, dan language server-nya (VLS, ditulis dalam V). Seri 0.5 menambahkan tooling untuk agen coding: kompiler berbicara Model Context Protocol (`v mcp`), dan menyertakan agent skill (`v skills`). Bab 19 membahas keduanya.

## Orang-orangnya

V diciptakan dan dipimpin oleh **Alexander Medvednikov** (`medvednikov` di GitHub). Ini bukan proyek satu orang: GitHub menghitung **397 kontributor** ke repositori utama pada akhir 2026, dari banyak negara. Berdasarkan jumlah commit, yang paling aktif adalah `spytheman`, `yuyi98`, `felipensp`, `joe-conigliaro`, `metif12`, `ttytm`, `larpon`, `Delta456`, dan `kbkpbot` - para maintainer kompiler, standard library, dan tooling.

Di sekitar repositori ada komunitas yang menulis dokumentasi, menerjemahkan situs web dan buku ini, melaporkan bug, dan menjawab pertanyaan. Maskot resminya adalah **Veasel** - musang berbentuk V (namanya adalah V + weasel).

## Komunitas

Pengembangan, pertanyaan, dan diskusi desain terjadi secara terbuka: issue dan pull request GitHub, GitHub Discussions, dan server Discord (`discord.gg/vlang`) dengan kanal untuk kompiler, sintaks, ide, web framework, dan setiap backend. Presentasi dan artikel telah memperkenalkan V di konferensi dan di media cetak sejak 2019; proyek ini muncul di indeks TIOBE sejak 2025.

## Sumber

- [V (programming language)](https://en.wikipedia.org/wiki/V_(programming_language))
  di Wikipedia (teks di bawah CC BY-SA 4.0; dipakai di sini untuk fakta, bukan dikutip)
- Repositori [`vlang/v`](https://github.com/vlang/v): tanggal pembuatan,
  rilis, kontributor, dan riwayat commit
- `CHANGELOG.md`, `ROADMAP.md`, dan `doc/docs.md` milik repositori V
- Server Discord V Language (`discord.gg/vlang`), `#announcements`
  (dibaca December 2026; diringkas di sini tanpa nama pengguna)
- [vlang.io](https://vlang.io) dan [docs.vlang.io](https://docs.vlang.io)

Kompiler adalah otoritas final tentang apa itu V; lampiran ini adalah kisah bagaimana ia sampai di sana.
