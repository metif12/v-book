# Prakata

Buku ini mengajarkan bahasa pemrograman V dengan membangun program, satu ide
kecil setiap kali. Ia ditulis untuk orang yang belajar dengan melakukan: setiap
konsep datang bersama kode yang bisa Anda jalankan, dan kode di buku ini diuji
oleh kompiler V itu sendiri.

## Untuk siapa buku ini

Dua jenis pembaca:

- **Baru di V** - baca bab-bab secara berurutan, jalankan contohnya saat Anda
  menemukannya, dan pada pembacaan pertama berhenti sebelum bagian yang
  ditandai *Menyelam lebih dalam*.
- **Programmer berpengalaman** - setiap halaman juga berfungsi sebagai
  referensi. Lompat ke tabel, bagian *Menyelam lebih dalam* dan lampiran, lalu
  kembali ke bab yang baru bagi Anda.

Tidak diperlukan pengetahuan V sebelumnya. Pengalaman dengan bahasa lain -
terutama Go, C, Rust atau Python - membuat bab-bab awal cepat dilalui, tetapi
aturan bahasanya dijelaskan sejak awal.

## Cara membaca buku ini

Buku ini punya empat bagian:

- **Bagian I: Memulai** - instal V, tulis program pertama Anda, dan pelajari
  bentuk proyek V.
- **Bagian II: Konsep Pemrograman Umum** - variabel, tipe, fungsi, alur
  kontrol, memori, struct, enum, modul, koleksi dan penanganan error.
- **Bagian III: V Menengah** - generics, testing, konkurensi, pengembangan
  web, C interop, tooling, dan proyek lengkap.
- **Lampiran** - referensi kata kunci, operator dan sintaks, peta standard
  library, latihan dan terjemahan.

Setiap bab membangun dari bab sebelumnya, tetapi setiap halaman berdiri sendiri
saat Anda perlu mencari sesuatu. [Roadmap V](roadmap.md) mengubah buku ini
menjadi sebuah jalur: ia menyebutkan urutan membacanya dan proyek yang dibangun
sepanjang jalan.

Beberapa konvensi berulang di setiap bab:

- **Tabel** merangkum aturan yang baru saja dijelaskan sebuah halaman.
- Bagian **Menyelam lebih dalam** membahas detail yang bisa Anda lewati pada
  pembacaan pertama.
- **Kesalahan umum** mencantumkan error yang benar-benar terjadi, beserta
  perbaikannya.
- **Latihan** di akhir halaman adalah latihan opsional.
- **Berikutnya** menautkan ke halaman berikutnya.

## Contoh kode

Setiap blok kode V di buku ini dikompilasi dan dijalankan secara otomatis di CI:

- Blok `v` dikompilasi dan dijalankan.
- Blok `v ignore` tidak dikompilasi (pseudocode atau contoh yang belum
  lengkap).
- Blok `v no_run` dikompilasi tetapi tidak dijalankan (contoh yang akan
  memblokir atau memerlukan input).
- Blok `output` menunjukkan persis apa yang dicetak blok di atasnya - dan CI
  gagal jika program dan output yang ditampilkan tidak pernah cocok.

Perintah shell muncul di blok `bash`; itu untuk terminal Anda, bukan untuk
tester. Untuk menjalankan sebuah contoh sendiri, taruh di sebuah file lalu
jalankan:

```bash
v run main.v
```

## Situs web

Buku ini juga sebuah situs web, dihasilkan dari Markdown yang sama ini oleh
program yang ditulis dalam V. Sidebar kiri adalah daftar isinya, `Ctrl`/`Cmd`+`K`
(atau `/`) membuka pencarian, dan temanya mengikuti sistem Anda sampai Anda
memilih terang atau gelap. Menu bahasa menjaga Anda di halaman yang sama ketika
terjemahannya tersedia, dan situsnya bekerja offline setelah Anda membukanya.

## Versi dan akurasi

Buku ini ditulis untuk **V 0.5.x** (0.5.3 selama revisi ini). Fitur yang
ditambahkan di seri 0.5 ditandai demikian. V masih pra-1.0, jadi detail kecil
bisa berubah: setiap klaim di sini telah diperiksa terhadap kompiler, dan ketika
sesuatu terlihat berbeda di mesin Anda, kompiler adalah sumber kebenarannya.

## Terjemahan

Buku ini tersedia dalam 16 bahasa selain Inggris. Lihat
[Lampiran F](appendix-f-translations.md) untuk daftar dan status masing-masing.

## Kontribusi

Buku ini adalah proyek komunitas. Sumber, issue tracker dan panduan terjemahan
berada di [repositori GitHub](https://github.com/metif12/v-book). Koreksi,
latihan baru dan bantuan terjemahan semuanya diterima.
