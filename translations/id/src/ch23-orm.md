# Bab 23: ORM dan Database

Sebagian besar program akhirnya menyimpan sesuatu: pengguna, pesanan, catatan. Jawaban yang biasa adalah database relasional, dan V menyertakan ORM (object-relational mapping) yang memungkinkan Anda menulis query dalam V sendiri.

ORM ini berstatus **alpha**: ia bekerja, tetapi harapkan perubahannya.

## In this chapter

- [Getting Started](ch23-01-getting-started.md)
- [Models and a Complete Example](ch23-02-models-and-a-complete-example.md)
- [Reading Results and Queries](ch23-03-reading-results-and-queries.md)

## Menyelam lebih dalam

- ORM menerjemahkan blok Anda ke SQL saat kompilasi: nama field yang tidak ada pada struct adalah compile error, bukan error runtime.
- API lama berbasis pemanggilan fungsi (`orm.new_query`, `QueryBuilder`) sudah deprecated dan akan dihapus setelah 2027-08-17; pakai sintaks `sql db { ... }` untuk kode baru.
- Referensi dan daftar driver ada di `vlib/orm/` dan `vlib/db/`.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `insert Customer{...} into Customer` | Compile error: ORM insert requires a variable | Assign struct ke variabel dulu |
| Tidak ada field `id` di awal | Tabel tidak punya primary key yang bisa dipakai ORM | Mulai dengan `id int @[primary; serial]` |
| Lupa `!` atau `or` | Compile error: query mengembalikan result | Tambahkan `!` atau `or { ... }` |
| Memperlakukan `?string` sebagai `string` | Ia option | Buka dengan `or { '' }` atau match |

## Latihan

1. Modelkan `Book` dengan title, author dan year, sisipkan dua, lalu pilih yang terbit setelah 2000.
2. Tambahkan field `?string` dan cetak baris yang nilainya `none`.
3. Perbarui satu baris dan tunjukkan perubahannya dengan select baru.

## Berikutnya

[Bab 24: Formal Verification dan V](ch24-formal-verification.md)
