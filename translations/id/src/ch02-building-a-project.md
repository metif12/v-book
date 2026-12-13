# Bab 2: Membangun Proyek

Sebuah program lebih dari sekadar satu file. Proyek V memiliki tata letak folder, manifest, formatter dan test - dan `v` menyediakan keempatnya. Bab ini menyiapkan alur kerja yang akan Anda pakai untuk setiap proyek setelahnya.

## Yang akan Anda pelajari

- [Struktur Proyek](ch02-01-project-structure.md) - folder, modul dan titik masuk.
- [v.mod](ch02-02-vmod.md) - manifest proyek dan dependensinya.
- [Memformat dengan v fmt](ch02-03-formatting.md) - satu gaya kanonik, ditulis oleh alatnya.
- [Menguji dengan v test](ch02-04-testing.md) - test yang berjalan dengan satu perintah.

## Sedikit cicipan

`v init` membuat kerangka proyek di direktori saat ini. `main.v`-nya adalah program yang sudah Anda kenal:

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

Lalu empat perintah bab ini:

```bash
v run .        # run the project
v fmt -w .     # format it
v test .       # run its tests
v mod graph    # inspect its dependencies
```

## Cara membaca bab ini

- **Baru dengan V:** ikuti keempat halaman secara berurutan - semuanya saling membangun.
- **Datang dari bahasa lain:** perbedaan yang menarik adalah aturan V satu modul per direktori dan tidak adanya file package manager selain `v.mod`.
- **Menyiapkan proyek baru:** tabel referensi di [Struktur Proyek](ch02-01-project-structure.md) dan [v.mod](ch02-02-vmod.md) sudah cukup.

## Ringkasan

Sekarang Anda punya proyek yang berjalan, memformat dan menguji dirinya sendiri. Bab berikutnya adalah bahasanya sendiri.

## Berikutnya

[Bab 3: Konsep Umum](ch03-common-concepts.md)
