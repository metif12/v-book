# Prakata

Buku ini mengajarkan bahasa pemrograman V dengan membangun program, satu ide kecil setiap kali. Ia ditulis untuk orang yang belajar dengan melakukan: setiap konsep datang bersama kode yang bisa Anda jalankan.

## Untuk siapa buku ini

Dua jenis pembaca:

- **Baru di V** - baca bab-bab secara berurutan, jalankan contohnya saat Anda menemukannya, dan pada pembacaan pertama berhenti sebelum bagian yang ditandai *Menyelam lebih dalam*.
- **Programmer berpengalaman** - setiap halaman juga berfungsi sebagai referensi. Lompat ke tabel, bagian *Menyelam lebih dalam* dan lampiran, lalu kembali ke bab yang baru bagi Anda.

Tidak diperlukan pengetahuan V sebelumnya. Pengalaman dengan bahasa lain - terutama Go, C, Rust atau Python - membuat bab-bab awal cepat dilalui, tetapi aturan bahasanya dijelaskan sejak awal.

## Bagaimana buku ini disusun

Buku ini punya empat bagian:

- **Bagian I: Memulai** - instal V, tulis program pertama Anda, dan pelajari bentuk proyek V.
- **Bagian II: Konsep Pemrograman Umum** - variabel, tipe, fungsi, alur kontrol, memori, struct, enum, modul, koleksi dan penanganan error.
- **Bagian III: V Menengah** - generics, testing, konkurensi, pengembangan web, C interop, tooling, dan proyek lengkap.
- **Lampiran** - referensi kata kunci, operator dan sintaks, peta standard library, latihan, sejarah V, dan terjemahan.

Setiap bab membangun dari bab sebelumnya, tetapi setiap halaman berdiri sendiri saat Anda perlu mencari sesuatu. [Roadmap V](roadmap.md) mengubah buku ini menjadi sebuah jalur: ia menyebutkan urutan membacanya dan proyek yang dibangun sepanjang jalan.

## Cara membaca satu halaman

Beberapa konvensi berulang di setiap bab:

- **Tabel** merangkum aturan yang baru saja dijelaskan sebuah halaman.
- Bagian **Menyelam lebih dalam** membahas detail yang bisa Anda lewati pada pembacaan pertama.
- **Kesalahan umum** mencantumkan error yang benar-benar terjadi, beserta perbaikannya.
- **Latihan** di akhir halaman adalah latihan opsional.
- **Berikutnya** menautkan ke halaman berikutnya.

## Contoh kode

- Blok `v` adalah program V lengkap yang bisa Anda jalankan.
- Blok `v ignore` adalah pseudocode atau contoh yang belum lengkap - tidak dimaksudkan untuk dijalankan.
- Blok `v no_run` lengkap tetapi akan memblokir atau memerlukan input, jadi ditampilkan tanpa dijalankan.
- Blok `output` menunjukkan persis apa yang dicetak blok di atasnya.

Perintah shell muncul di blok `bash`; itu untuk terminal Anda. Untuk menjalankan sebuah contoh sendiri, taruh di sebuah file lalu jalankan:

```bash
v run main.v
```

Buku ini ditulis untuk **V 0.5.x** (0.5.3 selama revisi ini), dan fitur yang ditambahkan di seri 0.5 ditandai demikian. V masih pra-1.0, jadi detail kecil bisa berubah - ketika sesuatu terlihat berbeda di mesin Anda, kompiler adalah sumber kebenarannya.

## Menggunakan situs web

Buku ini juga sebuah situs web. Sidebar kiri adalah daftar isinya, `Ctrl`/`Cmd`+`K` (atau `/`) membuka pencarian, dan temanya mengikuti sistem Anda sampai Anda memilih terang, sepia, redup atau gelap. Menu bahasa menjaga Anda di halaman yang sama ketika terjemahannya tersedia, dan situsnya bekerja offline setelah Anda membukanya.

## Terjemahan

Buku ini tersedia dalam 16 bahasa selain Inggris. Lihat [Lampiran F](appendix-f-translations.md) untuk daftar dan status masing-masing.

## Kontribusi

Koreksi, latihan baru dan bantuan terjemahan diterima. Lihat [Lampiran J](appendix-j-how-this-book-is-made.md) untuk cara buku ini dibuat dan di mana sumbernya berada.
