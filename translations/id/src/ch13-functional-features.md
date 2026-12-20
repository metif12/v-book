# Bab 13: Fitur Fungsional

V bukan bahasa fungsional, tetapi ia meminjam bagian-bagian yang membuat kode lebih pendek: fungsi adalah nilai, bisa diteruskan ke fungsi lain, dan bisa membawa variabel dari scope tempat ia ditulis.

## Di bab ini

- [Fungsi sebagai nilai](ch13-01-functions-as-values.md)
- [Closure](ch13-02-closures.md)
- [Metode array dan pengurutan](ch13-03-array-methods-and-sorting.md)
- [Tipe fungsi](ch13-04-function-types.md)

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Memakai variabel luar tanpa mendaftarkannya | Compile error: must be explicitly listed as inherited variable | Tulis `fn [x] () { ... }` |
| Mengharapkan tangkapan menulis balik | Variabel luarnya tidak berubah | Kembalikan nilainya, atau tangkap container bersama |
| Memanggil `nums.reduce(...)` | Fungsi tidak dikenal | Pakai loop |
| Komparator memakai `int` alih-alih `&int` | Type mismatch | Pakai `fn (a &int, b &int) int` |

## Referensi

| Bentuk | Arti |
|---|---|
| `fn (int) int` | Tipe fungsi |
| `fn (x int) int { ... }` | Fungsi anonim |
| `fn [x, mut y] () { ... }` | Closure dengan tangkapan |
| `arr.map(fn (x T) U { ... })` | Transformasi setiap elemen |
| `arr.filter(fn (x T) bool { ... })` | Pertahankan elemen yang cocok |
| `arr.any(...)` / `arr.all(...)` | Apakah satu / semua cocok |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | Urutan kustom |

## Latihan

1. Tulis `fn apply_all(xs []int, f fn (int) int) []int` yang memetakan `f` ke seluruh array.
2. Bangun closure penghitung dan jelaskan mengapa variabel luarnya tidak berubah.
3. Urutkan array string berdasarkan panjangnya dengan `sort_with_compare`.

## Berikutnya

[Bab 14: Konkurensi](ch14-concurrency.md)
