# Filosofi dan Tujuan V

V mendeskripsikan dirinya dalam satu kalimat: *sederhana, cepat, aman,
terkompilasi - untuk mengembangkan perangkat lunak yang mudah dipelihara*.
Kalimat itu adalah ringkasan desain, dan sebagian besar aturan bahasa ini
mengikutinya. Mengetahui ringkasannya membuat V lebih mudah dipelajari: ketika
sebuah aturan terlihat tidak biasa, biasanya ada alasan yang bisa Anda sebutkan.

## Sederhana

V bertujuan menjadi bahasa kecil yang bisa Anda pelajari dalam satu akhir pekan
dan tetap diingat. Dalam sebagian besar kasus hanya ada satu cara melakukan
sesuatu, sehingga kode yang ditulis orang asing terasa familiar:

- Tanpa inheritance, tanpa exception, tanpa null (di luar `unsafe`), tanpa
  nilai undefined.
- Satu gaya resmi, yang ditegakkan oleh `v fmt` - tidak ada yang perlu
  diperdebatkan.
- Seperangkat kecil kata kunci dan operator (lihat [Lampiran A](appendix-a-keywords.md)
  dan [Lampiran B](appendix-b-operators.md)).
- Generics, tipe sum dan kode saat kompilasi ada, tetapi ditulis dengan lugas.

Tujuannya bukan minimalisme demi minimalisme. Bahasa yang lebih kecil lebih
mudah dibaca, lebih mudah diajarkan, dan lebih mudah dijaga stabil.

## Cepat

Cepat berarti dua hal di V:

- **Kompilasi cepat.** Kompilernya ditulis dalam V dan dibuat untuk
  mengompilasi dirinya sendiri serta proyek biasa dengan cepat. Itulah sebabnya
  siklus edit-jalankan terasa instan dan `v run` dipakai di sepanjang buku ini.
- **Program cepat.** V secara default mengompilasi ke C yang mudah dibaca, jadi
  toolchain C yang melakukan optimasi berat, dan program V mendapat performa
  yang sama dengan C yang setara. Tidak ada runtime yang perlu dipasang: server
  web hanyalah satu biner kecil.

## Aman

Keamanan di V sebagian besar soal default:

- Variabel dan struct immutable kecuali Anda menandainya `mut`.
- Argumen fungsi immutable kecuali pemanggilnya menulis `mut`.
- Array dan string diperiksa batasnya.
- Tidak ada null. Nilai yang mungkin tidak ada adalah `?T`, dan yang mungkin
  gagal adalah `!T` - dan kompiler memaksa Anda menangani keduanya.
- Tipe sum plus `match` membuat "salah satu bentuk ini" eksplisit.

Pilihan-pilihan ini berbiaya sedikit pengetikan dan menyelamatkan satu kelas
bug. Bab 9 membahas model error; Bab 4 membahas memori dan kepemilikan.

## Mudah dipelihara

Kemudahan dipelihara adalah tujuan yang dilayani tiga lainnya: kode yang mudah
diubah bertahun-tahun kemudian. V mengejarnya dengan format standar, bahasa
yang ringkas, test bawaan (file `_test.v` dengan `assert`), dokumentasi yang
dihasilkan dari komentar dokumentasi, dan standard library yang mencakup
pekerjaan sehari-hari. Sebuah proyek adalah `v.mod` dan pohon file `.v` - tanpa
build system yang perlu direkonstruksi.

## Trade-off

Sebuah filosofi juga soal apa yang ditolak dilakukan sebuah bahasa. Pilihan V
bersifat pragmatis, bukan puristis:

- **Manajemen memori adalah pilihan.** Default-nya adalah GC tracing, tetapi
  `-autofree`, `-gc none`, `-prealloc` dan pemeriksaan `-ownership` opsional
  memungkinkan Anda bergerak di spektrum dari kemudahan ke kendali (Bab 18).
- **C adalah fitur.** V mengompilasi ke C dan berbicara dengan C tanpa seremoni,
  jadi ia memakai kembali toolchain dan library berumur puluhan tahun alih-alih
  menyembunyikannya.
- **Pragmatisme di atas kemurnian.** Fitur hadir ketika sudah siap, dan
  proyeknya mengatakan itu alih-alih berpura-pura sebaliknya. V masih pra-1.0:
  bahasanya masih berubah, dan kompiler selalu menjadi otoritas akhir.
- **Kompatibilitas dengan tujuan.** Seri V 0.5 menjaga program lama tetap
  berjalan sejauh mampu sementara kompiler V3 menjadi default, dan menghapus
  ejaan lama hanya ketika penggantinya sudah mapan.

## Tujuannya

Tujuan proyek yang dinyatakan, secara singkat:

- Bahasa untuk **perangkat lunak yang mudah dipelihara** yang juga nyaman
  ditulis.
- **Kompilasi cepat** dan **program cepat** tanpa runtime yang berat.
- **Aman secara default**, dengan jalan keluar (`unsafe`) ketika mesin
  menuntutnya.
- **C interop** dan **kompilasi silang** sebagai fitur kelas satu, sehingga
  satu basis kode bisa dikirim ke mana saja.
- **Tool sudah termasuk**: formatter, test runner, dokumentasi, profiler,
  package manager, dan kini tooling agen di [Bab 19](ch19-tooling.md).

Proyek ini melacak apa yang tersisa sebelum 1.0 di
[roadmap](https://github.com/vlang/v/blob/master/ROADMAP.md)-nya, dan catatan
rilisnya ada di [vlang.io](https://vlang.io).

## Bagaimana ini muncul di buku

Anda akan bertemu filosofi ini sebagai aturan konkret. Ketika sebuah bab
menjelaskan *mengapa* V melakukan sesuatu dengan cara tertentu - mengapa error
adalah nilai, mengapa `mut` eksplisit, mengapa model memori punya beberapa mode
- biasanya itu salah satu dari empat pilar ini yang tampak.

Jika Anda ingin kata-kata resminya alih-alih ringkasan ini, baca dokumentasi V
di [docs.vlang.io](https://docs.vlang.io) dan halaman utama bahasanya di
[vlang.io](https://vlang.io).
