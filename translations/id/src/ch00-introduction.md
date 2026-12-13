# Pengantar

*Buku Bahasa Pemrograman V* adalah panduan lengkap untuk [bahasa pemrograman V](https://vlang.io) — bahasa yang sederhana, cepat, aman, dan terkompilasi untuk membangun perangkat lunak yang mudah dipelihara.

## Apa itu V

V adalah bahasa kecil dengan tipe statis yang mengompilasi ke biner native melalui C (dan ke JavaScript atau kode mesin native dengan sebuah flag). Bahasa ini dirancang untuk dipelajari dalam satu akhir pekan namun tetap dipakai untuk sistem sungguhan: server web, alat command-line, kompiler.

- **Sederhana** - satu cara untuk menulis sebagian besar hal, tanpa inheritance, minim seremoni.
- **Cepat** - kompilernya cepat, dan program berjalan secepat kode C-nya.
- **Aman** - tanpa null secara default (`?T` dan `!T` sebagai gantinya), variabel immutable secara default, array dengan pemeriksaan batas.
- **Mudah dipelihara** - bahasa kecil dengan standard library yang kaya.

## Untuk siapa buku ini

Untuk kedua jenis pembaca:

- **Baru di pemrograman atau di V** - baca bab-bab secara berurutan dan berhenti sebelum bagian *Menyelam lebih dalam*.
- **Programmer berpengalaman** - setiap halaman juga berfungsi sebagai referensi: lompat ke tabel, bagian *Menyelam lebih dalam* dan lampiran.

Tidak diperlukan pengetahuan V sebelumnya. Pengalaman dengan bahasa lain membuat bab-bab awal cepat dilalui.

## Cara menggunakan buku ini

Buku ini terorganisir menjadi beberapa bagian:

- **Bagian I: Memulai** - instal V, tulis program pertama Anda, pahami struktur proyek.
- **Bagian II: Konsep Pemrograman Umum** - variabel, tipe, fungsi, alur kontrol, memori, struct, enum, modul, koleksi, penanganan error.
- **Bagian III: V Menengah** - generics, testing, konkurensi, pengembangan web, C interop, fitur lanjutan, tooling, dan proyek lengkap.
- **Lampiran** - referensi kata kunci, operator dan sintaks, peta standard library, latihan dan terjemahan.

Setiap bab membangun dari bab sebelumnya, tetapi setiap halaman juga berdiri sendiri saat Anda perlu mencari sesuatu.

## Contoh kode

Setiap blok kode V di buku ini dikompilasi dan dijalankan secara otomatis di CI:

- Blok `v` dikompilasi dan dijalankan.
- Blok `v ignore` tidak dikompilasi (pseudocode atau contoh yang belum lengkap).
- Blok `v no_run` dikompilasi tetapi tidak dijalankan (contoh yang akan memblokir atau memerlukan input).
- Blok `output` menunjukkan persis apa yang dicetak blok di atasnya - dan CI gagal jika program dan output yang ditampilkan tidak pernah cocok.

## Versi dan akurasi

Buku ini ditulis untuk **V 0.5.x** (0.5.3 selama revisi ini). Fitur yang ditambahkan di seri 0.5 ditandai demikian. V masih pra-1.0, jadi detail kecil bisa berubah - setiap klaim di sini telah diperiksa terhadap kompiler, dan ketika sesuatu terlihat berbeda di mesin Anda, kompiler adalah sumber kebenarannya.

## Terjemahan

Buku ini tersedia dalam 16 bahasa. Lihat [Lampiran F](appendix-f-translations.md) untuk daftar lengkap.

## Kontribusi

Buku ini adalah proyek komunitas. Lihat [repositori GitHub](https://github.com/metif12/v-book) untuk cara berkontribusi.
