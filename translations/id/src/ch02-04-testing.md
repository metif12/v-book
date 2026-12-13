# Menguji dengan v test

Test adalah dokumentasi yang bisa dijalankan: mereka menunjukkan apa yang seharusnya dilakukan kode dan gagal ketika kode berhenti melakukannya. V menyertakan test runner, jadi tidak ada yang perlu dipasang.

## Test pertama Anda

Test berada di file yang namanya berakhiran `_test.v`, di samping kode yang diuji, dan setiap test adalah fungsi yang namanya diawali `test_`:

```v
fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Jalankan dari akar proyek:

```bash
v test .
```

## Menjalankan test

| Perintah | Yang dijalankan |
|---|---|
| `v test .` | Setiap file `_test.v` di bawah direktori saat ini |
| `v test path/` | Setiap test di pohon direktori itu |
| `v path/add_test.v` | Satu file test secara langsung (cara mereproduksi satu kegagalan) |

## Membaca kegagalan

Ketika sebuah assertion gagal, V menunjukkan file, baris, fungsi, ekspresi dan kedua sisinya:

```text
FAIL  [2/2] ... add_test.v
add_test.v:7: fn test_add
   > assert add(-1, 1) == 1
     Left value (len: 1): `0`
    Right value (len: 1): `1`
```

Nilai kiri adalah hasil ekspresi (`0`); nilai kanan adalah yang diharapkan test (`1`). Perbaikannya bisa di kode atau di ekspektasinya - di sini test-nya yang salah: `-1 + 1` adalah `0`.

## Satu run yang lulus

```text
---- Testing... ----------------------------------------------------------------
OK      76.210 ms .../add_test.v
--------------------------------------------------------------------------------
Summary for all V _test.v files: 1 passed, 1 total. Elapsed time: 794 ms, on 1 job.
```

Waktu berubah setiap run; baris ringkasan - `1 passed, 1 total` - adalah yang penting.

## Bagaimana test ditemukan

- File harus berakhiran `_test.v`.
- Fungsi harus diawali `test_` dan tidak mengambil argumen.
- File test termasuk modul yang sama dengan kode di sampingnya, sehingga helper bisa dipanggil langsung, tanpa import.

## Assertion

`assert` adalah jantung sebuah test: ia memeriksa sebuah ekspresi dan menghentikan test dengan laporan ketika ekspresi itu false.

```v
fn test_strings() {
    s := 'V book'
    assert s.contains('book')
    assert s.len == 6
}
```

Apa pun yang bertipe `bool` bisa di-assert: perbandingan, keanggotaan (`x in arr`), pemeriksaan tipe `is`, pemanggilan fungsi yang mengembalikan `bool`.

## Menyelam lebih dalam

- Test berjalan paralel secara default, jadi mereka tidak boleh bergantung pada urutan satu sama lain atau pada file bersama.
- Test yang mengembalikan `!` atau `?` bisa meneruskan error alih-alih meng-assert-nya.
- Bab lengkapnya - coverage, benchmark, atribut assert, tata letak proyek - ada di [Bab 11: Testing](ch11-testing.md).

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Fungsi bernama `add_test()` | Tidak pernah ditemukan sebagai test | Beri nama `test_add()` |
| File bernama `tests.v` | Tidak ikut terambil | Ganti nama menjadi `tests_test.v` |
| Fungsi test dengan parameter | Tidak dijalankan | Jangan ambil argumen |
| Meng-assert `assert x = 1` | Itu assignment, bukan perbandingan | Pakai `==` |

## Latihan

1. Tulis `div(a int, b int) int` dan test untuknya, termasuk apa yang terjadi ketika `b` adalah 0.
2. Rusak sebuah assertion dengan sengaja dan baca laporan kegagalannya.
3. Uji fungsi yang mengembalikan `?int`: assert `none` dan sebuah nilai nyata.

## Berikutnya

[Bab 3: Konsep Umum](ch03-common-concepts.md)
